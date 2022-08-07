# -*- coding: utf-8 -*-
"""REMix datasets.

This module contains class definitons of objects used to handle REMix instances
input data.

Todo:
    * Integrate REMix functions get_limited_df, merge_dfs, to_dat, read_file
      directly fromthe framework code.
    * Decouple parallel classes to transform this in an independent module.
"""
from .functions import get_limited_df, merge_dfs, to_dat, read_file
import attrs
from pathlib import Path
from os.path import join, exists
from .validator import ValidatorScenario
from .reports import ReportDataPackage
from .errors import DuplicateFileError
from .schemas import is_timeseries, is_map
from .schemas import default_dataframes, distribute_dictionary

@attrs.define
class ScenarioData:
    """REMix scenario dataset.

    This class main function is to contain a REMix scenario dataset.
    It is mainly designed to be used with its .from_path() method which
    parses a filepath containing .dat or .csv files into a dictionary
    of dataframes.

    Attributes:
        path : Path where the items input files are located.
        errors : List containing reading errors.
        files : List of files contained in the object.
        name : Name of the scenario.
        parent_files : Files of parent scenario.
        version : REMix model version.
        dataframes: Dataframes contained in the object.
        roundts : If true the output functions will round time series values.   
    """
    path: Path = attrs.field(default=None)
    errors: list = attrs.field(factory=list)
    files: list = attrs.field(factory=list)
    name: str = attrs.field(default="base")
    parent_files: list = attrs.field(default=None)
    version: str = attrs.field(default="latest")
    dataframes: dict = attrs.field(default=None)
    roundts: bool = attrs.field(default=False)
    arranged_files: dict = attrs.field(init=False)
    sets: dict = attrs.field(init=False)
    parameters: dict = attrs.field(init=False)
    timeseries: dict = attrs.field(init=False)
    maps: dict = attrs.field(init=False)
    set: dict = attrs.field(init=False)
    parameter: dict = attrs.field(init=False)
    profile: dict = attrs.field(init=False)
    map: dict = attrs.field(init=False)

    def _find_files(self):
        files = list(Path(self.path).glob("*.dat"))
        if len(files) == 0:
            files = list(Path(self.path).glob("*.csv"))
        files = [str(p) for p in files]
        self.files.extend(files)

    def _arrange_files(self):
        """
        If multiple subscenarios are present, it ensures all file names are
        lowercase and creates a dictionary with file names, which are the same
        but belong to different subscenarios.
        """
        self.arranged_files = {}
        for ifile in self.files:
            file_name = str(Path(ifile).name).lower()
            if file_name not in self.arranged_files.keys():
                self.arranged_files[file_name] = []
            self.arranged_files[file_name].append(ifile)

    def _split_parameters_sets(self):
        self.sets = {k: v for k, v in self.arranged_files.items()
                     if k.lower().startswith("set_")}
        parameters = {k: v for k, v in self.arranged_files.items(
        ) if not (k.lower().startswith("set_"))}
        parameters = {k: v for k, v in parameters.items(
        ) if not k.lower() == "version"}
        self.parameters = {k: v for k, v in parameters.items() 
                           if not (is_timeseries(k) or is_map(k))}
        self.timeseries = {k: v for k, v in parameters.items() 
                           if is_timeseries(k)}
        self.maps = {k: v for k, v in parameters.items() if is_map(k)}

    def _search_duplicates(self):
        duplicates = [str(ifile).lower() for ifile in self.files if len(
            [f for f in self.files 
             if str(f).lower() == str(ifile).lower()]) > 1]
        if len(duplicates) > 0:
            for dup in duplicates:
                error = DuplicateFileError(filename=dup)
                self.errors.append(error)

    def _assign_attributes(self, descriptor=None):
        if descriptor is None:
            short_sets = {k.replace("set_", ""):v for k, v in self.dataframes["sets"].items()}
            self.set = Container(short_sets, "Sets")
            self.parameter = Container(self.dataframes["parameters"], "Parameters")
            self.profile = Container(self.dataframes["timeseries"], "Profiles")
            short_maps = {k.replace("map_", ""):v for k, v in self.dataframes["maps"].items()}
            self.map = Container(short_maps, "Maps")
        else:
            short_sets = {k.replace("set_", ""):v for k, v in descriptor["sets"].items()}
            self.set = Container(short_sets, "Sets")
            self.parameter = Container(descriptor["parameters"], "Parameters")
            self.profile = Container(descriptor["timeseries"], "Profiles")
            short_maps = {k.replace("map_", ""):v for k, v in descriptor["maps"].items()}
            self.map = Container(short_maps, "Maps")           

    def inherit(self, output_path, buffer=False, format="csv"):
        """Main inheritance method. Converts dataframes into .csv or .dat files.

        Arguments:
            output_path : Directory where the scenario will be written to.
            buffer : If true, this function will return the dataframes.
            format : Format of the inherited files.
        """
        #dataframes = self.get_dataframes()
        sets = self.set.serialize()
        sets = {f"set_{k}":v for k, v in sets.items()}
        parameters = self.parameter.serialize()
        timeseries = self.profile.serialize()
        maps = self.map.serialize()
        maps = {f"map_{k}":v for k, v in maps.items()}
        extension = ".dat" if format == "dat" else ".csv"
        for ifile, setlist in sets.items():
            filename = "set_" + ifile + extension
            with open(join(output_path,filename), 'w') as outData:
                for element in setlist:
                    outData.write(str(element) + "\n")
        for element in [parameters, timeseries, maps]:                
            for ifile, df in element.items():
                filename = ifile + extension
                if extension == ".dat":
                    to_dat(df, join(output_path,filename))                
                else:
                    df.to_csv(join(output_path,filename))      
        dataframes = {"sets": sets, "maps": maps, 
                      "parameters": parameters, "timeseries": timeseries}
        return dataframes if buffer else None

    def _inherit_dataframes(self):
        sets = self._inherit_sets()
        parameters = self._inherit_parameters()
        timeseries = self._inherit_timeseries()
        maps = self._inherit_maps()
        self.dataframes = {"sets": sets, "parameters": parameters,
                           "timeseries": timeseries, "maps": maps}

    def _inherit_sets(self):
        files = {}
        for name, path_list in self.sets.items():
            df = read_file(path_list[-1])
            if len(df.index) == 0:
                setlist = df.columns.tolist()
            else:
                setlist = df.index.tolist()
            if len(setlist) > 0:
                if isinstance(setlist[0], tuple):
                    setlist = [" . ".join(i) for i in setlist]
            _name = name.replace(".dat", "").replace(".csv", "").lower()
            files[_name] = setlist
        return files

    def _inherit_parameters(self):
        files = {}
        for name, path_list in self.parameters.items():
            df_list = [read_file(path) for path in path_list]
            df_list = [df for df in df_list if df is not None]
            df = merge_dfs(df_list)
            files[name.replace(".dat", "").replace(".csv", "").lower()] = df
        return files

    def _inherit_maps(self):
        files = {}
        for name, path_list in self.maps.items():
            df_list = [read_file(path) for path in path_list]
            df_list = [df for df in df_list if df is not None]
            df = merge_dfs(df_list)
            files[name.replace(".dat", "").replace(".csv", "").lower()] = df
        return files

    def _inherit_timeseries(self):
        files = {}
        for name, path_list in self.timeseries.items():
            df_list = [read_file(path) for path in path_list]
            df_list = [df for df in df_list if df is not None]
            df = merge_dfs(df_list)
            if self.roundts:
                df = get_limited_df(df, name)
            files[name.replace(".dat", "").replace(".csv", "").lower()] = df
        return files

    def get_dataframes(self):
        """Method to get this scenario dataframes."""
        self.update_dataframes()
        return self.dataframes

    def update_dataframes(self):
        sets = self.set.serialize()
        sets = {f"set_{k}":v for k, v in sets.items()}
        parameters = self.parameter.serialize()
        timeseries = self.profile.serialize()
        maps = self.map.serialize()
        maps = {f"map_{k}":v for k, v in maps.items()}
        dataframes = {"sets": sets, "maps": maps, 
                      "parameters": parameters, "timeseries": timeseries}
        self.dataframes = dataframes

    @classmethod
    def from_path(cls, path, parent_files=None, version="latest", name="base"):
        """Factory method to create an instance of ScenarioData from a 
        filepath. 

        Arguments:
            path : String or path of the input files to be parsed. 
            parent_files : Files of a parent scenario.
            version : REMix model version, defaults to latest.
            name : name of the scenario, defaults to base.
        """
        instance = cls(path=path, parent_files=parent_files, 
                       version=version, name=name)
        if isinstance(instance.path, str):
            instance.path = Path(instance.path)
        if instance.parent_files is not None:
            instance.files.extend(instance.parent_files)
        instance._find_files()
        instance._arrange_files()
        instance._split_parameters_sets()
        instance._search_duplicates()
        instance._inherit_dataframes()
        instance._assign_attributes()
        return instance

    @classmethod
    def from_dataframes(cls, dataframes: dict, 
                        version="latest", name="default"):
        """Factory method to create an instance of ScenarioData from a 
        dictionary of dataframes. 

        Arguments:
            dataframes : Dictionary of input dataframes.
            version : REMix model version, defaults to latest.
            name : name of the scenario, defaults to default.
        """
        defaults_deep = default_dataframes(version=version, flat=False)
        if dataframes.keys() == defaults_deep.keys():
            for element in dataframes.keys():
                missing = [ky for ky in dataframes[element].keys() 
                           if ky not in defaults_deep[element].keys()]
                if len(missing) > 0:
                    mssn = "[" + " ".join(missing).strip(" ") + "]"
                    raise KeyError("the keys: {0} at {1} are not valid".format(
                                   mssn, element))
        else:
            defaults_shallow = default_dataframes(version=version, flat=True)
            missing = [ky for ky in dataframes.keys() 
                        if ky not in defaults_shallow.keys()]
            if len(missing) > 0:
                mssn = "[" + " ".join(missing).strip(" ") + "]"
                raise KeyError("the keys: {0} are not valid".format(
                                mssn))
            dataframes = distribute_dictionary(dataframes)
        instance = cls(path=None, version=version, name=name, 
                   dataframes=dataframes)
        instance._assign_attributes(descriptor=dataframes)
        return instance

    @classmethod
    def init(cls, version="latest"):
        latest_df = default_dataframes(version=version, column_names=True)
        instance = cls.from_dataframes(latest_df)
        return instance

class Container:
    def __init__(self, descriptor, name="Container"):
        self.name = name
        if not isinstance(descriptor, dict):
            raise TypeError("To initialize Container a dictionary was expected")
        for k, v in descriptor.items():
            setattr(self, k, v)
    def __repr__(self):
        _attrs = [a for a in dir(self) if not a.startswith('__') and not callable(getattr(self, a))]
        _attrs = [a for a in _attrs if a != "name"]
        return f"{self.name} with the following items: {_attrs}"
    def __str__(self):
        _attrs = [a for a in dir(self) if not a.startswith('__') and not callable(getattr(self, a))]
        _attrs = [a for a in _attrs if a != "name"]
        return f"{self.name} with the following items: {_attrs}"
    def serialize(self):
        serialized = self.__dict__.copy()
        serialized = {s:v for s, v in serialized.items() if s != "name"}
        return serialized

@attrs.define
class DataPackage:
    """REMix data package. Container of one or more scenarios.

    Attributes:
        path : Main directory of the package.
        version : List of files contained in the object.  
    """
    path: Path = attrs.field(default=None)
    version: str = attrs.field(default="latest")
    scenarios: dict = attrs.field(factory=dict)
    report: ReportDataPackage = attrs.field(init=False)

    def __attrs_post_init__(self):
        if isinstance(self.path, str):
            self.path = Path(self.path)
        self.find_scenarios()

    def find_scenarios(self):
        current = ScenarioData.from_path(self.path, version=self.version)
        self.scenarios["base"] = current
        subscenarios = [p for p in Path(self.path).iterdir() 
                        if (p != Path(self.path)) and (p.is_dir())]
        parent = current
        for sub in subscenarios:
            name = Path(sub).name
            self.exhaust_subscenarios(sub, parent, name)

    def exhaust_subscenarios(self, current_path, parent, name):
        this = ScenarioData.from_path(
            current_path, parent_files=parent.files, 
            version=self.version, name=name)
        self.scenarios[name] = this
        subscenarios = [c for c in list(Path(current_path).glob("**")) 
                        if (c != current_path) and (c.is_dir())] 
        if len(subscenarios) == 0:
            return
        else:
            for sub in subscenarios:
                name_part = Path(sub).name
                self.exhaust_subscenarios(
                    sub, this, "{}/{}".format(name, name_part))

    def inherit_scenario(self, scenario, output_path=None):
        """Inherit one scenario of the input files.

        Arguments:
            scenario : Name of inherited scenario.
            output_path : If given will write files to this path.  
        """
        if output_path is not None:
            dataframes = self.scenarios[scenario].inherit(
                output_path=output_path, buffer=True)
        else:
            dataframes = self.scenarios[scenario].get_dataframes()
        return dataframes

    def inherit_all(self, output_path):
        """Inherit all scenarios in the package to individual directories.

        Arguments:
            output_path : Main target directory.
        """
        for scenario in self.scenarios.keys():
            scenario_output = join(
                output_path, "{}".format(scenario.replace("/", "_")))
            if not exists(scenario_output):
                Path(scenario_output).mkdir(parents=True, exist_ok=True)
            self.inherit_scenario(scenario=scenario, output_path=scenario_output)

    def validate(self, output_path=None, selected=None, 
                 ignore_timeseries=False):
        """Validates scenarios all or some scenarios of the package.

        Arguments:
            output_path : If given, will imherit files to this path.
            selected : String or list of strings with scenarios to validate.
            ignore_timeseries : If true, time series will not be validated.
        """
        report = {}
        report["path"] = str(self.path)
        report["remixDataVersion"] = self.version
        report["scenarios"] = []
        if selected is not None:
            if isinstance(selected, str):
                selected = [selected]
            scenarios = {sc: self.scenarios[sc] for sc in selected}
        else:
            scenarios = self.scenarios

        for name in scenarios.keys():
            if output_path is not None:
                scenario_output = join(
                    output_path, "{}".format(name.replace("/", "_")))
                if not exists(scenario_output):
                    Path(scenario_output).mkdir(parents=True, exist_ok=True)
            else:
                scenario_output = None
            dataframes = self.inherit_scenario(
                                scenario=name, output_path=scenario_output)
            validator = ValidatorScenario(
                                    dataframes=dataframes,
                                    path=scenario_output,
                                    version=self.scenarios[name].version,
                                    name=name, 
                                    input_errors=self.scenarios[name].errors)
            validator.setup()
            scenario_report = validator.validate(
                                            ignore_timeseries=ignore_timeseries)
            report["scenarios"].append(scenario_report)
        self.report = ReportDataPackage(report)
        if output_path is not None:
            self.report.to_yaml(join(output_path, "{}.yaml".format("report")))
        return self.report
