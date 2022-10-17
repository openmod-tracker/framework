# -*- coding: utf-8 -*-
"""REMix datasets.

This module contains class definitons of objects used to handle REMix instances
input data.

Todo:
    * Implement caching to harmonize with inheritance.
"""
import copy
from collections.abc import MutableMapping
from collections.abc import MutableSequence
from collections.abc import MutableSet
from os.path import exists
from os.path import join
from pathlib import Path

import attrs
from pandas import DataFrame

from remix.framework.metadata.schemas import default_dataframes
from remix.framework.metadata.schemas import distribute_dictionary
from remix.framework.metadata.schemas import is_map
from remix.framework.metadata.schemas import is_timeseries
from remix.framework.tools.utilities import get_limited_df
from remix.framework.tools.utilities import merge_dfs
from remix.framework.tools.utilities import read_file
from remix.framework.tools.utilities import to_dat


class ScenarioData:
    """REMix scenario dataset.

    This class's main function is to contain a REMix scenario dataset.
    It is mainly designed to be used with its .from_path() method which
    parses a file path containing .dat or .csv files into a dictionary
    of dataframes.

    If working with notebooks, it is recommended to use the init method.

    Attributes:
        path : Path where the items input files are located.
        errors : List containing reading errors.
        files : List of files contained in the object.
        name : Name of the scenario.
        parent_files : Files of parent scenario.
        version : REMix model version.
        dataframes: Dataframes contained in the object.
        roundts : If 1, the output functions will round time series values.
    """
    def __init__(self, **kwargs) -> None:

        dataframes = kwargs.get("dataframes", None)
        self.errors = kwargs.get("errors", [])
        self.files = kwargs.get("files", [])
        self.logger = lambda x: None
        self.name = kwargs.get("name", "base")
        self.parent_files = kwargs.get("files", None)
        self.path = kwargs.get("path", None)
        self.roundts = kwargs.get("roundts", 0)
        self.version = kwargs.get("version", "latest")

        self.ready = False

        self.dataframes = default_dataframes()

        self.assign_attributes(descriptor=self.dataframes)

        self.datafields_lookup = {}
        datafields = {
            "sets": "set",
            "parameters": "parameter",
            "maps": "map",
            "timeseries": "profile"
        }

        if dataframes is not None:
            for k, v in dataframes.items():
                for df_key, df in v.items():
                    obj = getattr(self, datafields[k])
                    obj.add(df, df_key.replace("set_", "").replace("map_", ""))

    def _find_files(self):
        files = list(Path(self.path).glob("*.dat"))
        if len(files) == 0:
            files = list(Path(self.path).glob("*.csv"))
        files = [str(p) for p in files]
        self.files.extend(files)
        self.files = list(set(self.files))

    def _arrange_files(self):
        """
        If multiple subscenarios are present, it ensures all file names are
        lowercase and creates a dictionary with file names, which are the same
        but belong to different subscenarios.
        """
        self.arranged_files = {}
        for ifile in self.files:
            file_name = str(Path(ifile).name).lower()
            if file_name not in self.arranged_files:
                self.arranged_files[file_name] = []
            self.arranged_files[file_name].append(ifile)

    def _split_parameters_sets(self):
        self.sets = {
            k: v for k, v in self.arranged_files.items() if k.lower().startswith("set_")
        }
        parameters = {
            k: v
            for k, v in self.arranged_files.items()
            if not (k.lower().startswith("set_"))
        }
        parameters = {k: v for k, v in parameters.items() if not k.lower() == "version"}
        self.parameters = {
            k: v for k, v in parameters.items() if not (is_timeseries(k) or is_map(k))
        }
        self.timeseries = {k: v for k, v in parameters.items() if is_timeseries(k)}
        self.maps = {k: v for k, v in parameters.items() if is_map(k)}

    def _search_duplicates(self):
        duplicates = [
            str(ifile).lower()
            for ifile in self.files
            if len([f for f in self.files if str(f).lower() == str(ifile).lower()]) > 1
        ]
        if len(duplicates) > 0:
            raise RuntimeError("Duplicate files found in the input")

    def assign_attributes(self, descriptor=None):
        """This method is the main updating method. If it is run without an argument, it will assign
        its dataframes to its Container objects. If it is run with a descriptor, the descriptor can
        be used to initialize the Containers. It is recommended that this last option is not
        done outside of the from_dataframes method.

        Args:
            descriptor (DataFrame, optional): Descriptor containing REMix dataframes in deep form.
                                              Defaults to None.
        """
        if descriptor is None:
            short_sets = {
                k.replace("set_", ""): v for k, v in self.dataframes["sets"].items()
            }
            self.set = container_factory(short_sets, "Sets")()
            self.parameter = container_factory(
                self.dataframes["parameters"], "Parameters"
            )()
            self.profile = container_factory(
                self.dataframes["timeseries"], "Profiles"
            )()
            short_maps = {
                k.replace("map_", ""): v for k, v in self.dataframes["maps"].items()
            }
        else:
            short_sets = {
                k.replace("set_", ""): v for k, v in descriptor["sets"].items()
            }
            self.set = container_factory(short_sets, "Sets")()
            self.parameter = container_factory(descriptor["parameters"], "Parameters")()
            self.profile = container_factory(descriptor["timeseries"], "Profiles")()
            short_maps = {
                k.replace("map_", ""): v for k, v in descriptor["maps"].items()
            }

        self.map = container_factory(short_maps, "Maps")()

    def write(self, output_path=None, inspect=False, fileformat="csv"):
        """Main inheritance method. Converts dataframes into .csv or .dat files.

        Arguments:
            output_path : Directory where the scenario will be written to.
            inspect : If true, this function will return the dataframes.
            fileformat : Format of the inherited files.
        """
        dataframes = self.get_dataframes()
        sets = dataframes["sets"]
        parameters = dataframes["parameters"]
        timeseries = dataframes["timeseries"]
        maps = dataframes["maps"]
        extension = ".dat" if fileformat == "dat" else ".csv"
        for ifile, setlist in sets.items():
            filename = ifile + extension
            if len(setlist) > 0:
                with open(
                    join(output_path, filename), "w", encoding="UTF-8"
                ) as out_data:
                    self.logger(f"Inheriting data for file {ifile}")
                    for element in setlist:
                        out_data.write(str(element) + "\n")
        for element in [parameters, timeseries]:
            for ifile, dataframe in element.items():
                filename = ifile + extension
                if isinstance(dataframe, list):
                    dataframe = merge_dfs(dataframe)
                if not dataframe.empty:
                    self.logger(f"Inheriting data for file {ifile}")
                    if extension == ".dat":
                        to_dat(dataframe, join(output_path, filename))
                    else:
                        dataframe.to_csv(join(output_path, filename))

        for ifile, dataframe in maps.items():
            filename = ifile + extension
            self.logger(f"Inheriting data for file {ifile}")
            if isinstance(dataframe, list):
                dataframe = merge_dfs(dataframe)
            to_dat(dataframe, join(output_path, filename))

        dataframes = {
            "sets": sets,
            "maps": maps,
            "parameters": parameters,
            "timeseries": timeseries,
        }
        return dataframes if inspect else None

    def _inherit_dataframes(self):
        sets = self._inherit_sets()
        parameters = self._inherit_parameters()
        timeseries = self._inherit_timeseries()
        maps = self._inherit_maps()
        self.dataframes = {
            "sets": sets,
            "parameters": parameters,
            "timeseries": timeseries,
            "maps": maps,
        }

    def _inherit_sets(self):
        files = {}
        for name, path_list in self.sets.items():
            if len(path_list) > 1:
                path_list.sort(key=lambda x: len(Path(x).parents))
                self.logger(f"{name} was inherited from {path_list[-1]}")
            dataframe = read_file(path_list[-1])
            dataframe = DataFrame() if dataframe is None else dataframe
            setlist = dataframe.index.tolist()
            _name = name.replace(".dat", "").replace(".csv", "").lower()
            files[_name] = setlist
        return files

    def _inherit_parameters(self):
        files = {}
        for name, path_list in self.parameters.items():
            path_list.sort(key=lambda x: len(Path(x).parents))
            df_list = [read_file(path) for path in path_list]
            df_list = [frame for frame in df_list if frame is not None]
            dataframe = merge_dfs(df_list)
            _name = name.replace(".dat", "").replace(".csv", "").lower()
            files[_name] = dataframe
        return files

    def _inherit_maps(self):
        files = {}
        for name, path_list in self.maps.items():
            path_list.sort(key=lambda x: len(Path(x).parents))
            df_list = [read_file(path) for path in path_list]
            df_list = [frame for frame in df_list if frame is not None]
            dataframe = merge_dfs(df_list)
            files[name.replace(".dat", "").replace(".csv", "").lower()] = dataframe
        return files

    def _inherit_timeseries(self):
        files = {}
        for name, path_list in self.timeseries.items():
            path_list.sort(key=lambda x: len(Path(x).parents))
            df_list = [read_file(path) for path in path_list]
            df_list = [frame for frame in df_list if frame is not None]
            dataframe = merge_dfs(df_list)
            if self.roundts:
                dataframe = get_limited_df(dataframe, name, _logger=self.logger)
            files[name.replace(".dat", "").replace(".csv", "").lower()] = dataframe
        return files

    def get_dataframes(self):
        """Method to get this scenario dataframes."""
        if not self.ready:
            self.inherit()
        self.update_dataframes()
        return self.dataframes

    def update_dataframes(self):
        """Update dataframes using the current state of containers"""
        sets = self.set.serialize()
        sets = {f"set_{k}": v for k, v in sets.items()}
        parameters = self.parameter.serialize()
        timeseries = self.profile.serialize()
        maps = self.map.serialize()
        maps = {f"map_{k}": v for k, v in maps.items()}
        dataframes = {
            "sets": sets,
            "maps": maps,
            "parameters": parameters,
            "timeseries": timeseries,
        }
        self.dataframes = dataframes

    def inherit(self):
        """Build dataframes based on the given input files"""
        if isinstance(self.path, str):
            self.path = Path(self.path)
        self._arrange_files()
        self._split_parameters_sets()
        self._search_duplicates()
        self._inherit_dataframes()
        self.assign_attributes()
        self.ready = True

    @classmethod
    def from_path(
        cls,
        path,
        parent_files=None,
        version="latest",
        name="base",
        roundts=1,
        logger=lambda x: None,
        inherit=False,
    ):
        """Factory method to create an instance of ScenarioData from a
        filepath.

        Arguments:
            path : String or path of the input files to be parsed.
            parent_files : Files of a parent scenario.
            version : REMix model version, defaults to "latest".
            name : name of the scenario, defaults to "base".
        """
        instance = cls(
            path=path,
            parent_files=parent_files,
            version=version,
            name=name,
            logger=logger,
            roundts=roundts,
        )
        if parent_files is not None:
            instance.files.extend(parent_files)
        instance._find_files()
        if inherit:
            instance.inherit()
        return instance

    @classmethod
    def from_dataframes(cls, dataframes: dict, version="latest", name="default"):
        """Factory method to create an instance of ScenarioData from a
        dictionary of dataframes.

        Arguments:
            dataframes : Dictionary of input dataframes.
            version : REMix model version, defaults to "latest".
            name : name of the scenario, defaults to "default".
        """
        defaults_deep = default_dataframes(version=version, flat=False)
        if dataframes.keys() == defaults_deep.keys():
            for element in dataframes:
                missing = [
                    ky for ky in dataframes[element] if ky not in defaults_deep[element]
                ]
                if len(missing) > 0:
                    mssn = "[" + " ".join(missing).strip(" ") + "]"
                    raise KeyError(f"the keys: {mssn} at {element} are not valid")
        else:
            defaults_shallow = default_dataframes(version=version, flat=True)
            missing = [ky for ky in dataframes if ky not in defaults_shallow]
            if len(missing) > 0:
                mssn = "[" + " ".join(missing).strip(" ") + "]"
                raise KeyError(f"the keys: {mssn} are not valid")
            dataframes = distribute_dictionary(dataframes)

        instance = cls(path=None, version=version, name=name, dataframes=dataframes)
        instance.ready = True
        return instance

    # TODO: Convert to the standard init
    @classmethod
    def from_template(
        cls,
        template=None,
        version="latest",
        index_names=False,
        column_names=False,
        as_lists=False,
    ):
        """Use this method to initialize an empty scenario.
        Arguments:
            template : Template describing the data elements needed.
            version : REMix model version, defaults to "latest".
            index_names : If true, the templates will have index names.
            column_names : If true, the templates will have column names.
            as_list : If true, the templates will be given as lists.
        """
        latest_df = default_dataframes(
            version=version,
            template=template,
            column_names=column_names,
            index_names=index_names,
            as_lists=as_lists,
        )
        instance = cls.from_dataframes(latest_df)
        instance.ready = True
        return instance


def container_factory(descriptor, name="Container"):
    """Dynamic instantiation of classes is very tricky. This factory function takes care
       of this.

    Args:
        descriptor (Mapping) : A mapping describing the properties of the instantiated class.
        name (str, optional) : Name of the container class. Defaults to "Container".

    Raises:
        TypeError : If the descriptor given is not a mapping, we raise an error.

    Returns:
        object : container_factory class
    """
    # TODO: Try to write with type instead.
    # cls = type("Test", (,), {"a": 1, "b": lambda self, x: x})
    class Class:
        """Generic container class"""

        def __init__(self):
            self.name = name
            for key, value in descriptor.items():
                if isinstance(value, (MutableSet, MutableMapping, MutableSequence)):
                    value = copy.deepcopy(value)
                setattr(self, "_" + key.lower(), value)

        def __repr__(self):
            _attrs = [
                a
                for a in dir(self)
                if not a.startswith("_") and not callable(getattr(self, a))
            ]
            _attrs = [a for a in _attrs if a != "name"]
            return f"{self.name} with the following items: {_attrs}"

        def __str__(self):
            _attrs = [
                a
                for a in dir(self)
                if not a.startswith("_") and not callable(getattr(self, a))
            ]
            _attrs = [a for a in _attrs if a != "name"]
            return f"{self.name} with the following items: {_attrs}"

        def add(self, new_data, label):
            if f"_{label}" in self.__dict__.keys():
                current_data = getattr(self, f"_{label}")
                if self.name == "Sets":
                    current_data.extend(new_data)
                else:
                    setattr(self, "_" + label, merge_dfs([new_data, current_data]))

        def serialize(self):
            """Covnert the container into a dictionary"""
            serialized = self.__dict__.copy()
            serialized = {s.strip("_"): v for s, v in serialized.items() if s != "name"}
            return serialized

    for k, _ in descriptor.items():
        setattr(Class, k.lower(), __managed_attribute(k))
    Class.__name__ = name.title()
    return Class


def __managed_attribute(name: str):
    storage_name = "_" + name.lower()

    @property
    def prop(self):
        return getattr(self, storage_name)

    @prop.setter
    def prop(self, value):
        setattr(self, storage_name, value)

    return prop


@attrs.define
class DataPackage:
    """REMix data package. Container of one or more scenarios.

    Attributes:
        path : Main directory of the package.
        version : List of files contained in the object.
    """

    path: Path = attrs.field(default=None)
    version: str = attrs.field(default="latest")
    roundts: int = attrs.field(default=0)
    logger = attrs.field(default=lambda x: None)
    scenarios: dict = attrs.field(factory=dict)

    def __attrs_post_init__(self):
        if isinstance(self.path, str):
            self.path = Path(self.path)
        self.find_scenarios()

    def find_scenarios(self):
        """Find all the scenarios and its subscenarios in the data folder."""
        current = ScenarioData.from_path(
            self.path,
            version=self.version,
            roundts=self.roundts,
            logger=self.logger,
            inherit=False,
        )
        self.scenarios["base"] = current
        subscenarios = [
            p
            for p in Path(self.path).iterdir()
            if (p != Path(self.path)) and (p.is_dir())
        ]
        parent = current
        for sub in subscenarios:
            name = Path(sub).name
            self.exhaust_subscenarios(sub, parent, name)

    def exhaust_subscenarios(self, current_path, parent, name):
        """Recursive scenario finding task."""
        this = ScenarioData.from_path(
            current_path,
            parent_files=parent.files,
            version=self.version,
            name=name,
            roundts=self.roundts,
            logger=self.logger,
            inherit=False,
        )
        self.scenarios[name] = this
        subscenarios = [
            c
            for c in list(Path(current_path).glob("**"))
            if (c != current_path) and (c.is_dir())
        ]
        if len(subscenarios) == 0:
            return
        else:
            for sub in subscenarios:
                name_part = Path(sub).name
                self.exhaust_subscenarios(sub, this, f"{name}/{name_part}")

    def inherit_scenario(self, scenario, output_path=None, fileformat="dat"):
        """Inherit one scenario of the input files.

        Arguments:
            scenario : Name of inherited scenario.
            output_path : If given, will write files to this path.
        """
        if not self.scenarios[scenario].ready:
            self.scenarios[scenario].inherit()
        if output_path is not None:
            dataframes = self.scenarios[scenario].write(
                output_path=output_path, inspect=True, fileformat=fileformat
            )
        else:
            dataframes = self.scenarios[scenario].get_dataframes()
        return dataframes

    def inherit_all(self, output_path, fileformat="dat"):
        """Inherit all scenarios in the package to individual directories.

        Arguments:
            output_path : Main target directory.
        """
        for scenario in self.scenarios:
            output_name = scenario.replace("/", "_")
            scenario_output = join(output_path, f"{output_name}")
            if not exists(scenario_output):
                Path(scenario_output).mkdir(parents=True, exist_ok=True)
            self.inherit_scenario(
                scenario=scenario, output_path=scenario_output, fileformat=fileformat
            )
