"""

"""

import os

import attrs
from pandas import MultiIndex

from remix.framework.api.dataset import ScenarioData
from remix.framework.api.run import run_remix
from remix.framework.metadata.schemas import extract_sets
from remix.framework.metadata.schemas import sm
from remix.framework.tools.utilities import concat_ts
from remix.framework.tools.utilities import is_empty
from remix.framework.tools.utilities import merge_dfs
from remix.framework.tools.utilities import read_dat


@attrs.define
class Instance(ScenarioData):
    """This class sets up all lists necessary to build a full energy system model
    in REMix as empty lists. These are used in the model-building process to collect
    data in Pandas DataFrame format. Not all of these lists need to be filled to get
    a functional REMix model.
    """

    config: dict = attrs.field(default=None)
    datadir: str = attrs.field(default="./data")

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
        if not os.path.exists(self.datadir):
            os.mkdir(self.datadir)
        dataframes = super().write(self.datadir, inspect=inspect, fileformat=fileformat)
        return dataframes

    def infer_set_data(self):
        """Value-inference functionality for sets"""
        serialized_sets = self.set.serialize()
        serialized_params = self.parameter.serialize()
        serialized_profiles = self.profile.serialize()
        serialized_maps = self.map.serialize()

        non_empty_parameters = {k: v for k, v in serialized_params.items() if not is_empty(v)}
        non_empty_parameters = {k.lower(): v for k, v in non_empty_parameters.items()}
        non_empty_profiles = {k: v for k, v in serialized_profiles.items() if not is_empty(v)}
        non_empty_profiles = {k.lower(): v for k, v in non_empty_profiles.items()}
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

        infer_sets = {k: list(v) for k, v in infer_sets.items() if k.lower() not in ["set_profiletypes", "set_accnodesdata"]}

        # overwrite empty sets with automatically generated sets
        for _set, data in infer_sets.items():
            if _set[4:] in serialized_sets:
                if len(serialized_sets[_set[4:]]) == 0:
                    serialized_sets[_set[4:]] = data
                else:
                    serialized_sets[_set[4:]].extend(data)
                    serialized_sets[_set[4:]] = list(set(serialized_sets[_set[4:]]))
            else:
                serialized_sets[_set[4:]] = data

            # GAMS does not like set_years unsorted (maybe also others?)
            serialized_sets[_set[4:]].sort()

        self.assign_attributes(
            {"parameters": non_empty_parameters,
             "timeseries": non_empty_profiles,
             "maps": serialized_maps,
             "sets": serialized_sets}
        )

    # TODO: ADD A NICE REPR METHOD THAT TELLS US WHAT IS GOING IN THE MODEL
    # def __repr__(self) ...
    # TODO: find another name.
    @classmethod
    def from_template(
        cls,
        datadir="./data",
        template="tutorials",
        version="latest",
        index_names=False,
        column_names=True,
        as_lists=True,
    ):
        # TODO: Call the bottom constructor.
        instance = super().from_template(
            template=template,
            version=version,
            index_names=index_names,
            column_names=column_names,
            as_lists=as_lists,
        )
        instance.datadir = datadir
        return instance

    def from_dat_files(self, data_dir):
        file_names = (
            _file
            for _file in os.listdir(data_dir)
            if os.path.isfile(os.path.join(data_dir, _file))
        )

        dat_data = {f"list_{file_name[:-4]}": list(read_dat(os.path.join(data_dir, file_name)).index) if "set_" in file_name
                    else [read_dat(os.path.join(data_dir, file_name))] for file_name in file_names}

        dat_data["list_map_aggregateNodesModel"] = dat_data["list_map_aggregateNodesModel"][0]
        if "list_map_accNodes" in dat_data:
            dat_data["list_map_accNodes"] = dat_data["list_map_accNodes"][0]

        for key, value in dat_data.items():
            print(key, value)
            setattr(self, key, value)

        return self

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
    ):
        instance = super().from_path(path=path, parent_files=parent_files, version=version,
                                 name=name, roundts=roundts, logger=logger, inherit=inherit)

        serialized_sets = instance.set.serialize()
        serialized_params = instance.parameter.serialize()
        serialized_profiles = instance.profile.serialize()
        serialized_maps = instance.map.serialize()

        for key, param in serialized_params.items():
            if not isinstance(param, list):
                serialized_params[key] = [param]

        for key, profile in serialized_profiles.items():
            if not isinstance(param, list):
                serialized_profiles[key] = [profile]

        instance.assign_attributes(
            {"parameters": serialized_params,
             "timeseries": serialized_profiles,
             "maps": serialized_maps,
             "sets": serialized_sets}
        )
        return instance
