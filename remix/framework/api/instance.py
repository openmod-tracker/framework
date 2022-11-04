"""

"""
import os

import numpy as np
from pandas import DataFrame
from pandas import MultiIndex

from remix.framework.api.dataset import ScenarioData
from remix.framework.api.run import default_run_remix_kwargs
from remix.framework.api.run import run_remix
from remix.framework.schema.templates import default_dataframes
from remix.framework.schema.templates import extract_sets
from remix.framework.schema.templates import sm
from remix.framework.tools.utilities import is_empty
from remix.framework.tools.utilities import merge_dfs
from remix.framework.tools.utilities import merge_dicts
from remix.framework.tools.utilities import read_remix_gdx_all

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
        self.custom_defaults = kwargs.get("custom_defaults", None)
        self.schemas = {k.lower(): v for k, v in sm.get_schemas().items()}
        self.assign_attributes(
            descriptor=default_dataframes(as_lists=as_lists, index_names=True, column_names=True, schemas=self.schemas)
        )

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
        self.result = {}

    def run(
        self,
        scendir=".",
        resultfile="remix",
        lo=3,
        names=0,
        postcalc=1,
        roundts=1,
        keep=0,
        read_result=True,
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

        if read_result:
            resultdir = kwargs.get("resultdir", default_run_remix_kwargs["resultdir"])
            self.result = read_remix_gdx_all(f"{resultdir}/{resultfile}.gdx")
            self.calculate_transport_losses()
        return status

    def write(self, inspect=False, fileformat="csv", infer=True):
        if infer:
            self.infer_set_data()
        self.update_dataframes()

        if not os.path.exists(self.datadir):
            os.mkdir(self.datadir)
        dataframes = self.build_dataframes_to_write()
        dataframes = super().write(self.datadir, inspect=inspect, fileformat=fileformat, dataframes=dataframes)
        return dataframes

    def infer_set_data(self):
        """Value-inference functionality for sets"""
        serialized_params = self.parameter.serialize()
        serialized_profiles = self.profile.serialize()
        serialized_maps = self.map.serialize()

        non_empty_parameters = {k.lower(): v for k, v in serialized_params.items() if not is_empty(v)}
        non_empty_profiles = {k.lower(): v for k, v in serialized_profiles.items() if not is_empty(v)}
        non_empty_maps = {k.lower(): v for k, v in serialized_maps.items() if not is_empty(v)}

        infer_sets = {}
        for element in [non_empty_parameters, non_empty_profiles]:
            for parameter in element:
                # ASSUMING IS ORDERED, THIS IS UGLY, MAYBE CONSIDER HAVING NAMES IN SETS
                if parameter in self.schemas:
                    parameter_sets = extract_sets(self.schemas[parameter])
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
            if map_name in self.schemas:
                map_sets = extract_sets(self.schemas[map_name])
                if isinstance(non_empty_maps[_map], list):
                    for list_elem in non_empty_maps[_map]:
                        infer_sets = self._infer_sets_from_maps_dfs(infer_sets, list_elem, map_sets)
                else:
                    infer_sets = self._infer_sets_from_maps_dfs(infer_sets, non_empty_maps[_map], map_sets)

        infer_sets = {k: list(v) for k, v in infer_sets.items() if k.lower() not in ["set_profiletypes", "set_accnodesdata"]}

        # write automatically generated sets into .set attribute
        for _set, data in infer_sets.items():
            if _set.lower() not in NON_FILE_SETS:
                self.set.add(data, _set[4:])

    def _infer_sets_from_maps_dfs(self, infer_sets, df, map_sets):
        if isinstance(df.index, MultiIndex):
            for i, level in enumerate(df.index.levels):
                if map_sets[i] not in infer_sets:
                    infer_sets[map_sets[i]] = set(level)
                else:
                    infer_sets[map_sets[i]].update(level)
        return infer_sets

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

    def build_dataframes_to_write(self):
        sets = self.set.serialize()
        sets = {f"set_{k}": v for k, v in sets.items()}
        parameters = self.parameter.get_dataframes_with_defaults()
        timeseries = self.profile.serialize()
        maps = self.map.serialize()
        maps = {f"map_{k}": v for k, v in maps.items()}
        dataframes = {
            "sets": sets,
            "maps": maps,
            "parameters": parameters,
            "timeseries": timeseries,
        }
        return dataframes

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
            self.parameter = container_factory(self.dataframes["parameters"], "Parameters")(
                self.schemas, custom_defaults=self.custom_defaults
            )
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
            self.parameter = container_factory(descriptor["parameters"], "Parameters")(
                self.schemas, custom_defaults=self.custom_defaults
            )
            self.profile = container_factory(descriptor["timeseries"], "Profiles")()
            short_maps = {
                k.replace("map_", ""): v for k, v in descriptor["maps"].items()
            }

        self.map = container_factory(short_maps, "Maps")()

    def calculate_transport_losses(self):
        """Allocate losses for transport by coefPerFlow and coefPerDistance

        TODO: -Organize nicely and simplify where possible.
        TODO: -Create some tests for verification.
        TODO: -Include stuff like reactance, line/link aggregation/....

        """
        coef_per_flow = self.parameter.transport_coefperflow.copy()
        coef_per_flow.index.rename({"vintage": "years", "transport_techs": "techs"}, inplace=True)
        transport_loss_perFlow = self.result["transport_line_flows"].join(coef_per_flow, on=["techs", "years", "commodity"])
        result = self.parameter.transport_distanceparam.join(self.parameter.transport_coefperdistance)

        loss_per_flow_by_dist = (
            (result["distance"] * result["coefPerDistance"]).groupby(
                ["linksData", "transport_techs", "vintage", "commodity"]
            ).sum().to_frame(name="coefPerFlow")
        )

        aggregatenodesmodels = self.map.aggregatenodesmodel.index.to_frame().drop(columns=["nodesData"]).droplevel("nodesModel").squeeze()
        linkstartend_with_nodesmodel = self.parameter.transport_linkstartend.copy()
        linkstartend_with_nodesmodel.index = linkstartend_with_nodesmodel.index.set_levels(linkstartend_with_nodesmodel.index.get_level_values("nodesData").map(aggregatenodesmodels), level="nodesData")
        linkstartend_with_nodesmodel.droplevel(["nodesData"]).drop(columns=["start", "end"]).groupby(["linksData"]).sum()

        # get starts and ends for all lines
        m_start = linkstartend_with_nodesmodel.loc[:, "start"].values != 0
        m_end = linkstartend_with_nodesmodel.loc[:, "end"].values != 0
        linkstartend_with_nodesmodel.loc[m_end, "nodesModel_end"] = linkstartend_with_nodesmodel.loc[m_end].index.get_level_values("nodesData")
        linkstartend_with_nodesmodel.loc[m_start, "nodesModel_start"] = linkstartend_with_nodesmodel.loc[m_start].index.get_level_values("nodesData")

        # map
        linkstartend_with_nodesmodel_with_startend = linkstartend_with_nodesmodel.droplevel(["nodesData"]).drop(columns=["start", "end"]).groupby(["linksData"]).sum()
        loss_per_flow_by_dist_by_line = loss_per_flow_by_dist.join(linkstartend_with_nodesmodel_with_startend).groupby(["transport_techs", "vintage", "commodity", "nodesModel_end", "nodesModel_start"]).sum()
        loss_per_flow_by_dist_by_line.index.rename({"transport_techs": "techs", "vintage": "years"}, inplace=True)
        transport_loss_perDistance = self.result["transport_line_flows"].join(loss_per_flow_by_dist_by_line, on=["techs", "years", "commodity", "nodesModel_end", "nodesModel_start"])

        # Calculate the losses per distance and with that the base value for transport_perFlow
        loss_perDistance = self.result["transport_line_flows"]["value"] * transport_loss_perDistance["coefPerFlow"]
        transport_perFlow_base = self.result["transport_line_flows"]["value"] - loss_perDistance / 2

        # Calculate the losses per flow and total losses
        loss_perFlow = transport_perFlow_base / (1 + transport_loss_perFlow["coefPerFlow"] / 2) * transport_loss_perFlow["coefPerFlow"]

        # write results on self.result dictionary
        transport_losses = loss_perFlow + loss_perDistance
        self.result["transport_line_losses"] = transport_losses.to_frame(name="value")
        self.result["transport_line_losses"]["perFlow"] = loss_perFlow
        self.result["transport_line_losses"]["perDistance"] = loss_perDistance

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
        as_lists=False,
        custom_defaults=None
    ):
        instance = super().from_path(
            path=path,
            parent_files=parent_files,
            version=version,
            name=name,
            roundts=roundts,
            logger=logger,
            inherit=inherit,
            custom_defaults=custom_defaults
        )
        complete_descriptor = default_dataframes(as_lists=as_lists, column_names=True)
        descriptor = instance.dataframes
        for k, v in descriptor.items():
            for sk in v.keys():
                if k == "sets":
                    complete_descriptor[k][sk] = descriptor[k][sk]
                else:
                    complete_descriptor[k][sk] = merge_dfs([complete_descriptor[k][sk], descriptor[k][sk]])
        instance.assign_attributes(descriptor=complete_descriptor)
        instance.update_dataframes()
        return instance


def container_factory(descriptor, name="Container"):
    """Dynamic instantiation of classes is very tricky. This factory function takes care of this.

    Parameters
    ----------
    descriptor : Mapping
        A mapping describing the properties of the instantiated class.
    name : str, optional
         Name of the container class, by default "Container"
    custom_defaults : dict, optional
        Dictionary with default values for some datafields, by default None

    Returns
    -------
    object
        container_factory Class or Sets instance
    """
    class GenericDC:
        def __init__(self):
            self.name = name

        def __repr__(self):
            return f"{self.name} with the following items: {self._attrs}"

        def __str__(self):
            return f"{self.name} with the following items: {self._attrs}"

        def _check_label_on_add(self, label):
            """Check if the label of the datafield specified is valid.

            Parameters
            ----------
            label : str
                Label for the datafield

            Raises
            ------
            AttributeError
                If the label is available.
            """
            if label not in self._attrs:
                msg = (
                    f"The Instance {self.name} do not have any data with the label \"{label}\". Please check, if you"
                    "specified the correct label."
                )
                raise AttributeError(msg)

        def _make_attrs(self):
            """Extract all dataflieds of a class object."""
            _attrs = [
                a
                for a in dir(self)
                if not a.startswith("_") and not callable(getattr(self, a))
            ]
            self._attrs = [a for a in _attrs if a not in ["name", "custom_defaults"]]

        def add(self, new_data, label):
            """Add new data to the exsisting data while checking the validity of the new data beforehand.

            Parameters
            ----------
            new_data : pd.Dataframe, list
                New data to be added to the datacontainer.
            label : str
                Name of the data to be added.
            """
            self._check_label_on_add(label)
            self._check_datatype_on_add(new_data)

            current_data = getattr(self, f"_{label}")
            self._add(current_data, new_data, label)

        def serialize(self):
            """
            Covnert the container into a dictionary
              ^^
            Do not fix this typo, it breaks the api Tests. Hours wasted to try and fix it: 42
            Please increment if you added more to this counter against advised by it.

            Returns
            -------
            dict
                Dictionary containing datafields only.
            """
            return {s: self.__dict__[f"_{s}"] for s in self._attrs}


    class ListDC(GenericDC):

        def __init__(self):
            super().__init__()

            for key, value in descriptor.items():
                if isinstance(value, list):
                    setattr(self, "_" + key.lower(), value)
                else:
                    wrong_type = type(value)
                    raise TypeError(f"The element {k} has type {wrong_type} which is not valid, use a lists instead.")

            self._make_attrs()

        def _add(self, current_data, new_data, label):
            """Concatenate the new data given with the existing data.

            Parameters
            ----------
            current_data : list
                Existing data of the model.
            new_data : list
                New data to be added to the model.
            label : str
                Name of the datafield
            """
            current_data.extend(new_data)
            setattr(self, f"_{label}", sorted(list(set(current_data))))

        def _check_datatype_on_add(self, data):
            """Check if datatypes of new data are correct.

            Parameters
            ----------
            data : list
                Data to be added to the model.

            Raises
            ------
            TypeError
                If the data is not a list.
            """
            if not isinstance(data, list):
                wrong_type = type(data)
                raise TypeError(f"Datatype {wrong_type} cannot be added, please use a list.")


    class DataFrameDC(GenericDC):
        """Generic container class"""

        def __init__(self):
            super().__init__()

            for key, value in descriptor.items():
                if isinstance(value, (DataFrame, list)):
                    setattr(self, "_" + key.lower(), value)
                else:
                    wrong_type = type(value)
                    raise TypeError(f"The element {k} has type {wrong_type} which is not valid, try list or pandas.DataFrame")

            self._make_attrs()

        def _add(self, current_data, new_data, label):
            """Concatenate the new data given with the existing data.

            Parameters
            ----------
            current_data : pd.DataFrame
                Existing data of the model.
            new_data : pd.DataFrame
                New data to be added to the model.
            label : str
                Name of the datafield

            Raises
            ------
            ValueError
                In case illegal column names are provided in the new data.
            """
            if isinstance(current_data, DataFrame) and isinstance(new_data, DataFrame):
                if not set(new_data.columns).issubset(current_data.columns) and len(current_data.columns) > 0:
                    illegal = list(set(new_data.columns) - set(current_data.columns))
                    msg = (
                        f"You have provided the following illegal column names: \"" + "\", \"".join(illegal) +
                        f"\". The list of available column names for {label} are: \"" +
                        "\", \"".join(current_data.columns)+ "\"."
                    )
                    raise ValueError(msg)
                setattr(self, f"_{label}", merge_dfs([current_data, new_data]))
            else:
                current_data.append(new_data)

        def _check_datatype_on_add(self, data):
            """Check if datatypes of new data are correct.

            Parameters
            ----------
            data : pd.DataFrame
                Data to be added to the model.

            Raises
            ------
            TypeError
                If the data is not a pandas.DataFrame instance.
            """
            if not isinstance(data, (DataFrame, list)):
                wrong_type = type(data)
                raise TypeError(f"Datatype {wrong_type} cannot be added, please use a pandas.DataFrame.")


    class DataFrameDCWithDefaults(DataFrameDC):

        def __init__(self, schemas, custom_defaults=None):
            super().__init__()

            self.schemas = schemas
            self.custom_defaults = custom_defaults
            self._set_default_values_from_schemas()

        def _set_default_values_from_schemas(self):
            """Read schemas as set the defaults for all columns of all parameters."""
            required_schemas = {
                schema: self.schemas[schema] for schema in self.schemas if schema in self._attrs
            }
            self.defaults = {}

            for schema_name in required_schemas:
                index_names = [fk["fields"][0] for fk in required_schemas[schema_name]["foreignKeys"]]
                self.defaults[schema_name] = {
                    f.get("name"): float(f.get("constraints", {}).get("default", np.nan))
                    for f in required_schemas[schema_name]["fields"]
                    if f.get("name") not in index_names
                }
            if self.custom_defaults is not None:
                self.defaults = merge_dicts(self.defaults, self.custom_defaults, update_only=True)

        def get_dataframes_with_defaults(self):
            """Get dictionary of dataframes with missing values replaced by the default values.

            Returns
            -------
            dict
                Dictionary with the dataframes and missing values filled with defaults.
            """
            dataframes = {}
            for label in self._attrs:
                if isinstance(self.__dict__[f"_{label}"], list):
                    df_out = self.__dict__[f"_{label}"][0]
                    for df in self.__dict__[f"_{label}"][1:]:
                        df_out = merge_dfs([df_out, df])

                    dataframes[label] = df_out.fillna(self.defaults[label])
                else:
                    dataframes[label] = self.__dict__[f"_{label}"].fillna(self.defaults[label])
                dataframes[label] = dataframes[label].loc[:, ~(np.isnan(dataframes[label]).all())]
                dataframes[label] = dataframes[label].fillna(0)

            return dataframes

    if name == "Sets":
        c = ListDC
    elif name == "Parameters":
        c = DataFrameDCWithDefaults
    else:
        c = DataFrameDC

    for k, _ in descriptor.items():
        setattr(c, k.lower(), __managed_attribute(k))
    c.__name__ = name.title()
    return c


def __managed_attribute(name: str):
    storage_name = "_" + name.lower()

    @property
    def prop(self):
        return getattr(self, storage_name)

    @prop.setter
    def prop(self, value):
        setattr(self, storage_name, value)

    return prop
