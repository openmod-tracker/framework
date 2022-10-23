"""

"""
import os
from pandas import DataFrame, MultiIndex

from remix.framework.api.dataset import ScenarioData
from remix.framework.api.run import run_remix
from remix.framework.schema.templates import default_dataframes
from remix.framework.schema.templates import extract_sets
from remix.framework.schema.templates import sm
from remix.framework.tools.utilities import is_empty
from remix.framework.tools.utilities import merge_dfs

NON_FILE_SETS = ["set_distancetypes", "set_profiletypes"]  # Sets that are in the parameters but are no input files


class Instance(ScenarioData):
    """This class sets up all lists necessary to build a full energy system model
    in REMix as empty lists. These are used in the model-building process to collect
    data in Pandas DataFrame format. Not all of these lists need to be filled to get
    a functional REMix model.
    """

    def __init__(self, **kwargs) -> None:
        super().__init__(**kwargs)
        as_lists = kwargs.get("as_lists", False)
        self.assign_attributes(descriptor=default_dataframes(as_lists=as_lists))

        datafields = {
            "sets": "set",
            "parameters": "parameter",
            "maps": "map",
            "timeseries": "profile"
        }

        if self.dataframes is not None:
            for k, v in self.dataframes.items():
                for df_key, df in v.items():
                    obj = getattr(self, datafields[k])
                    obj.add(df, df_key.replace("set_", "").replace("map_", ""))

        self.update_dataframes()
        self.datadir = kwargs.get("datadir", "./data")
        self.config = kwargs.get("config", None)
        self.ready = True

    def run(
        self,
        scendir=".",
        resultfile="remix",
        lo=3,
        names=0,
        postcalc=1,
        roundts=1,
        keep=0,
        **kwargs,
    ):
        status = run_remix(
            datadir=self.datadir,
            scendir=scendir,
            resultfile=resultfile,
            lo=lo,
            names=names,
            postcalc=postcalc,
            roundts=roundts,
            keep=keep,
            **kwargs,
        )
        return status

    def write(self, inspect=False, fileformat="csv", infer=True):
        if infer:
            self.infer_set_data()
        self.update_dataframes()
        if not os.path.exists(self.datadir):
            os.mkdir(self.datadir)
        dataframes = super().write(self.datadir, inspect=inspect, fileformat=fileformat)
        return dataframes

    def infer_set_data(self):
        """Value-inference functionality for sets"""
        serialized_params = self.parameter.serialize()
        serialized_profiles = self.profile.serialize()
        serialized_maps = self.map.serialize()

        non_empty_parameters = {k.lower(): v for k, v in serialized_params.items() if not is_empty(v)}
        non_empty_profiles = {k.lower(): v for k, v in serialized_profiles.items() if not is_empty(v)}
        non_empty_maps = {k.lower(): v for k, v in serialized_maps.items() if not is_empty(v)}
        schemas = sm.get_schemas(self.version)
        schemas = {k.lower(): v for k, v in schemas.items()}

        infer_sets = {}
        for element in [non_empty_parameters, non_empty_profiles]:
            for parameter in element:
                # ASSUMING IS ORDERED, THIS IS UGLY, MAYBE CONSIDER HAVING NAMES IN SETS
                if parameter in schemas:
                    parameter_sets = extract_sets(schemas[parameter])
                    parameter_sets = [p for p in parameter_sets if p not in ["set_timemodel"]]
                    if isinstance(element[parameter], list):
                        element[parameter] = merge_dfs(element[parameter])
                    else:
                        element[parameter] = element[parameter]
                    if isinstance(element[parameter].index, MultiIndex):
                        for i, level in enumerate(element[parameter].index.levels):
                            current_level = [l for l in level if l not in ["global", "horizon"]]
                            if parameter_sets[i] not in infer_sets:
                                infer_sets[parameter_sets[i]] = set(current_level)
                            else:
                                infer_sets[parameter_sets[i]].update(current_level)
                    else:
                        current_level = [l for l in element[parameter].index.tolist() if l not in ["global", "horizon"]]
                        if parameter_sets[0] not in infer_sets:
                            infer_sets[parameter_sets[0]] = set(current_level)
                        else:
                            infer_sets[parameter_sets[0]].update(current_level)
        for _map in non_empty_maps:
            map_name = f"map_{_map}" 
            if map_name in schemas:
                map_sets = extract_sets(schemas[map_name])
                if isinstance(non_empty_maps[_map], list):
                    for list_elem in non_empty_maps[_map]:
                        if isinstance(list_elem, MultiIndex):
                            for i, level in enumerate(list_elem.index.levels):
                                if map_sets[i] not in infer_sets:
                                    infer_sets[map_sets[i]] = set(level)
                                else:
                                    infer_sets[map_sets[i]].update(level)
                else:
                    for i, level in enumerate(non_empty_maps[_map].index.levels):
                        if map_sets[i] not in infer_sets:
                            infer_sets[map_sets[i]] = set(level)
                        else:
                            infer_sets[map_sets[i]].update(level)

        infer_sets = {k: list(v) for k, v in infer_sets.items() if k.lower() not in ["set_profiletypes", "set_accnodesdata"]}

        # write automatically generated sets into .set attribute
        for _set, data in infer_sets.items():
            if _set.lower() not in NON_FILE_SETS:
                self.set.add(data, _set[4:])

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

    @classmethod
    def from_path(
        cls,
        path,
        parent_files=None,
        version="latest",
        name="base",
        roundts=1,
        logger=lambda x: None,
        inherit=True,
        as_lists=False
    ):
        instance = super().from_path(
            path=path,
            parent_files=parent_files,
            version=version,
            name=name,
            roundts=roundts,
            logger=logger,
            inherit=inherit
        )
        complete_descriptor = default_dataframes(as_lists=as_lists)
        descriptor = instance.dataframes
        for k, v in descriptor.items():
            for sk in v.keys():
                if as_lists and k != "sets":
                    complete_descriptor[k][sk] = [descriptor[k][sk]]
                else:
                    complete_descriptor[k][sk] = descriptor[k][sk]
        instance.assign_attributes(descriptor=complete_descriptor)
        instance.update_dataframes()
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
                if isinstance(value, (list, DataFrame)):
                    setattr(self, "_" + key.lower(), value)
                else:
                    wrong_type = type(value)
                    raise TypeError(f"The element {k} has type {wrong_type} which is not valid, try list or pandas.DataFrame")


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
            if f"_{label}" in self.__dict__.keys() and label != "name":
                if not isinstance(new_data, list) and not isinstance(new_data, DataFrame):
                    wrong_type = type(new_data)
                    raise TypeError(f"Datatype {wrong_type} cannot be added, please use a pandas.DataFrame or a list.")

                current_data = getattr(self, f"_{label}")
                if self.name == "Sets":
                    current_data.extend(new_data)
                    setattr(self, f"_{label}", sorted(list(set(current_data))))
                else:
                    if isinstance(current_data, DataFrame):
                        setattr(self, f"_{label}", merge_dfs([new_data, current_data]))
                    elif isinstance(current_data, list):
                        if isinstance(new_data, list):
                            current_data.extend(new_data)
                        elif isinstance(new_data, DataFrame):
                            current_data.append(new_data)
            else:
                msg = (
                    f"The Instance {self.name} do not have any data with the label \"{label}\". Please check, if you"
                    "specified the correct label."
                )
                raise AttributeError(msg)

        def serialize(self):
            """Covnert the container into a dictionary"""
            serialized = self.__dict__.copy()
            serialized = {s.strip("_"): v for s, v in self.__dict__.items() if s != "name"}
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
