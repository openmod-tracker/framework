"""

"""

import os

import attrs

from remix.framework.api.dataset import ScenarioData
from remix.framework.api.run import run_remix
from remix.framework.tools.utilities import concat_ts
from remix.framework.tools.utilities import merge_dfs
from remix.framework.tools.utilities import read_dat
from remix.framework.metadata.schemas import sm
from pandas import DataFrame, MultiIndex

@attrs.define
class REMixInstanceB(ScenarioData):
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
        """Set Inference Functionality"""
        # TODO: Extract to utilities.
        def is_empty(value):
            if isinstance(value, DataFrame):
                return value.empty
            if isinstance(value, list):
                return len(value) == 0

        def extract_sets(schema):
            this_sets = [f["reference"]["resource"] for f in schema["foreignKeys"]]
            return this_sets
            
        serialized_sets = self.set.serialize()
        serialized_params = self.parameter.serialize()
        serialized_profiles = self.profile.serialize()
        serialized_maps = self.map.serialize()

        non_empty_parameters = {k:v for k,v in serialized_params.items() if not is_empty(v)}
        non_empty_parameters = {k.lower(): v for k, v in non_empty_parameters.items()}
        non_empty_profiles = {k:v for k,v in serialized_profiles.items() if not is_empty(v)}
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
                            curent_level = [l for l in level if l not in ["global", "horizon"]]
                            if not parameter_sets[i] in infer_sets:
                                
                                infer_sets[parameter_sets[i]] = set(curent_level)
                            else:
                                infer_sets[parameter_sets[i]].update(curent_level)
                    else:
                        curent_level = [l for l in element[parameter].index.tolist() if l not in ["global", "horizon"]]
                        if not parameter_sets[0] in infer_sets:
                            infer_sets[parameter_sets[0]] = set(curent_level)
                        else:
                            infer_sets[parameter_sets[0]].update(curent_level)    

        infer_sets = {k: list(v) for k, v in infer_sets.items() if k.lower() not in ["set_profiletypes", "set_accnodesdata"]}
        serialized_sets.update(infer_sets)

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


class REMixInstance:
    """This class sets up all lists necessary to build a full energy system model
    in REMix as empty lists. These are used in the model-building process to collect
    data in Pandas DataFrame format. Not all of these lists need to be filled to get
    a functional REMix model.
    """

    def __init__(self, scen_dir="./data"):
        # initializing empty lists to fill with Pandas DataFrames, i.e. the model data
        self.config = None
        self.scen_dir = scen_dir
        if not os.path.exists(self.scen_dir):
            os.mkdir(self.scen_dir)

        self.list_accounting_converterActivity = []
        self.list_accounting_converterStartup = []
        self.list_accounting_converterUnits = []
        self.list_accounting_indicatorBounds = []
        self.list_accounting_indicatorBounds_links = []
        self.list_accounting_perIndicator = []
        self.list_accounting_transportDistance = []
        self.list_accounting_transportLines = []
        self.list_accounting_sourcesinkFlow = []
        self.list_accounting_storageUnits = []
        self.list_converter_activityProfile = []
        self.list_converter_capacityParam = []
        self.list_converter_coefficient = []
        self.list_converter_coefficientProfile = []
        self.list_converter_techParam = []
        self.list_nodesAccMap = []
        self.list_nodesAggr = []
        self.list_nodesData = []
        self.list_nodesModel = self.list_nodesData
        self.list_sourcesink_annualSum = []
        self.list_sourcesink_config = []
        self.list_sourcesink_profile = []
        self.list_storage_degradationParam = []
        self.list_storage_levelProfile = []
        self.list_storage_reservoirParam = []
        self.list_storage_sizeParam = []
        self.list_storage_SoCParam = []
        self.list_storage_techParam = []
        self.list_transport_coefficient = []
        self.list_transport_coefPerDistance = []
        self.list_transport_coefPerFlow = []
        self.list_transport_distanceParam = []
        self.list_transport_gridSegments = []
        self.list_transport_linesParam = []
        self.list_transport_linkStartEnd = []
        self.list_transport_reactPerDistance = []
        self.list_transport_techParam = []
        self.list_years = []
        self.list_yearsToCalc = []

    def import_from_dat_files(self, data_path):
        file_names = (
            file
            for file in os.listdir(data_path)
            if os.path.isfile(os.path.join(data_path, file))
        )
        data_dict = {
            "list_" + file_name[:-4]: read_dat(os.path.join(data_path, file_name))
            for file_name in file_names
        }

        for key, value in data_dict.items():
            setattr(self, key, value)

    def write_to_dat_files(self):
        self.__give_custom_names()
        self.__write_independent_sets_and_mapping()
        dfs_converter = self.__write_converter_parameters()
        dfs_indicator = self.__write_indicator_parameters()
        dfs_sourcesink = self.__write_sourcesink_parameters()
        dfs_storage = self.__write_storage_parameters()
        dfs_transport = self.__write_transport_parameters()
        self.__write_derived_set_activities(dfs_converter)
        self.__write_derived_set_commodities(dfs_converter, dfs_indicator)
        self.__write_derived_set_converter_techs(dfs_converter)
        self.__write_derived_set_gridsegments(dfs_transport)
        self.__write_derived_set_indicators(dfs_indicator)
        self.__write_derived_set_sourcesink_techs(dfs_sourcesink)
        self.__write_derived_set_storage_techs(dfs_storage)
        self.__write_derived_set_transport_techs(dfs_transport)

    def __give_custom_names(self):
        """Rename technologies and commodities according to user specifications
        set in config.yaml.
        """
        # rename all techs and commodities in model_data according to usr specifications
        # TODO
        # model_data.config["plotting"]["customCommodityNames"] -> user-defined names for commodities
        # model_data.config["plotting"]["customTechnologyNames"] -> user-defined names for technologies
        pass
        # return model_data_renamed

    def __write_independent_sets_and_mapping(self):
        # sets and aggregation mapping, basis for all models
        if len(self.list_nodesAggr) > 0:
            self.list_nodesAggr.to_dat(f"{self.scen_dir}/map_aggregateNodesModel.dat")

        if len(self.list_nodesData) > 0:
            with open(f"{self.scen_dir}/set_nodesData.dat", "w") as f:
                for i in self.list_nodesData:
                    f.write("{}\n".format(i))

        if len(self.list_nodesModel) > 0:
            with open(f"{self.scen_dir}/set_nodesModel.dat", "w") as f:
                for i in self.list_nodesModel:
                    f.write("{}\n".format(i))

            with open(f"{self.scen_dir}/set_nodesModelSel.dat", "w") as f:
                for i in self.list_nodesModel:
                    f.write("{}\n".format(i))

        if len(self.list_years) > 0:
            with open(f"{self.scen_dir}/set_years.dat", "w") as f:
                for i in self.list_years:
                    f.write("{}\n".format(i))

        if len(self.list_yearsToCalc) > 0:
            with open(f"{self.scen_dir}/set_yearsSel.dat", "w") as f:
                for i in self.list_yearsToCalc:
                    f.write("{}\n".format(i))

        # accounting nodes
        if len(self.list_nodesAccMap) > 0:
            self.list_nodesAccMap.to_dat(f"{self.scen_dir}/map_accNodes.dat")
            list_nodesAcc = list(
                sorted(set(self.list_nodesAccMap.index.get_level_values(1)))
            )

            with open(f"{self.scen_dir}/set_accNodes.dat", "w") as f:
                for i in list_nodesAcc:
                    f.write("{}\n".format(i))

    def __write_converter_parameters(self):
        # converter parameters
        converter_activityProfile = merge_dfs(self.list_converter_activityProfile)
        if not converter_activityProfile.empty:
            converter_activityProfile.round(4).to_dat(
                f"{self.scen_dir}/converter_activityProfile.dat"
            )

        converter_capacityParam = merge_dfs(self.list_converter_capacityParam)
        if not converter_capacityParam.empty:
            converter_capacityParam.round(3).to_dat(
                f"{self.scen_dir}/converter_capacityParam.dat"
            )

        converter_coefficient = merge_dfs(self.list_converter_coefficient)
        if not converter_coefficient.empty:
            converter_coefficient.round(3).to_dat(
                f"{self.scen_dir}/converter_coefficient.dat"
            )

        converter_coefficientProfile = merge_dfs(self.list_converter_coefficientProfile)
        if not converter_coefficientProfile.empty:
            converter_coefficientProfile.round(4).to_dat(
                f"{self.scen_dir}/converter_coefficientProfile.dat"
            )

        converter_techParam = merge_dfs(self.list_converter_techParam)
        if not converter_techParam.empty:
            converter_techParam.round(3).to_dat(
                f"{self.scen_dir}/converter_techParam.dat"
            )

        return {
            "converter_coefficient": converter_coefficient,
            "converter_capacityParam": converter_capacityParam,
        }

    def __write_indicator_parameters(self):
        # indicator parameters
        params = [
            "accounting_converterActivity",
            "accounting_converterStartup",
            "accounting_converterUnits",
            "accounting_indicatorBounds",
            "accounting_indicatorBounds",
            "accounting_indicatorBounds_links",
            "accounting_perIndicator",
            "accounting_perIndicator",
            "accounting_sourcesinkFlow",
            "accounting_storageUnits",
            "accounting_transportDistance",
            "accounting_transportLines",
        ]
        for param in params:
            df = merge_dfs(getattr(self, f"list_{param}"))
            setattr(self, param, df)
            if not df.empty:
                df.round(3).to_dat(f"{self.scen_dir}/{param}.dat")

        return {
            "accounting_converterActivity": self.accounting_converterActivity,
            "accounting_converterStartup": self.accounting_converterStartup,
            "accounting_converterUnits": self.accounting_converterUnits,
            "accounting_indicatorBounds": self.accounting_indicatorBounds,
            "accounting_indicatorBounds_links": self.accounting_indicatorBounds_links,
            "accounting_perIndicator": self.accounting_perIndicator,
            "accounting_sourcesinkFlow": self.accounting_sourcesinkFlow,
        }

    def __write_sourcesink_parameters(self):
        # source-sink parameters
        sourcesink_annualSum = merge_dfs(self.list_sourcesink_annualSum)
        if not sourcesink_annualSum.empty:
            sourcesink_annualSum.round(3).to_dat(
                f"{self.scen_dir}/sourcesink_annualSum.dat"
            )

        sourcesink_config = merge_dfs(self.list_sourcesink_config)
        if not sourcesink_config.empty:
            sourcesink_config.round(3).to_dat(f"{self.scen_dir}/sourcesink_config.dat")

        sourcesink_profile = concat_ts(self.list_sourcesink_profile)
        if not sourcesink_profile.empty:
            sourcesink_profile.round(3).to_dat(
                f"{self.scen_dir}/sourcesink_profile.dat"
            )

        return {"sourcesink_config": sourcesink_config}

    def __write_storage_parameters(self):
        # storage parameters
        storage_levelProfile = merge_dfs(self.list_storage_levelProfile)
        if not storage_levelProfile.empty:
            storage_levelProfile.round(3).to_dat(
                f"{self.scen_dir}/storage_levelProfile.dat"
            )

        storage_reservoirParam = merge_dfs(self.list_storage_reservoirParam)
        if not storage_reservoirParam.empty:
            storage_reservoirParam.round(3).to_dat(
                f"{self.scen_dir}/storage_reservoirParam.dat"
            )

        storage_sizeParam = merge_dfs(self.list_storage_sizeParam)
        if not storage_sizeParam.empty:
            storage_sizeParam.round(6).to_dat(f"{self.scen_dir}/storage_sizeParam.dat")

        storage_techParam = merge_dfs(self.list_storage_techParam)
        if not storage_techParam.empty:
            storage_techParam.round(3).to_dat(f"{self.scen_dir}/storage_techParam.dat")

        # storage state of charge and degradation features
        storage_SoCParam = merge_dfs(self.list_storage_SoCParam)
        if not storage_SoCParam.empty:
            storage_SoCParam.round(6).to_dat(f"{self.scen_dir}/storage_SoCParam.dat")

        storage_degradationParam = merge_dfs(self.list_storage_degradationParam)
        if not storage_SoCParam.empty:
            storage_degradationParam.round(3).to_dat(
                f"{self.scen_dir}/storage_degradationParam.dat"
            )

        return {"storage_reservoirParam": storage_reservoirParam}

    def __write_transport_parameters(self):
        # transport parameters

        # # corridor parameters
        transport_distanceParam = merge_dfs(self.list_transport_distanceParam)
        if not transport_distanceParam.empty:
            transport_distanceParam.round(3).to_dat(
                f"{self.scen_dir}/transport_distanceParam.dat"
            )

        transport_linkStartEnd = merge_dfs(self.list_transport_linkStartEnd)
        if not transport_linkStartEnd.empty:
            transport_linkStartEnd.round(3).to_dat(
                f"{self.scen_dir}/transport_linkStartEnd.dat"
            )

            linksData = sorted(
                list(set(transport_linkStartEnd.index.get_level_values(0)))
            )
            with open(f"{self.scen_dir}/set_linksData.dat", "w") as f:
                for i in linksData:
                    f.write("{}\n".format(i))

        # # network parameters
        transport_coefficient = merge_dfs(self.list_transport_coefficient)
        if not transport_coefficient.empty:
            transport_coefficient.round(4).to_dat(
                f"{self.scen_dir}/transport_coefficient.dat"
            )

        transport_coefPerDistance = merge_dfs(self.list_transport_coefPerDistance)
        if not transport_coefPerDistance.empty:
            transport_coefPerDistance.round(4).to_dat(
                f"{self.scen_dir}/transport_coefPerDistance.dat"
            )

        transport_coefPerFlow = merge_dfs(self.list_transport_coefPerFlow)
        if not transport_coefPerFlow.empty:
            transport_coefPerFlow.round(4).to_dat(
                f"{self.scen_dir}/transport_coefPerFlow.dat"
            )

        transport_gridSegments = merge_dfs(self.list_transport_gridSegments)
        if not transport_gridSegments.empty:
            transport_gridSegments.round(3).to_dat(
                f"{self.scen_dir}/transport_gridSegments.dat"
            )

        transport_linesParam = merge_dfs(self.list_transport_linesParam)
        if not transport_linesParam.empty:
            transport_linesParam.round(3).to_dat(
                f"{self.scen_dir}/transport_linesParam.dat"
            )

        transport_reactPerDistance = merge_dfs(self.list_transport_reactPerDistance)
        if not transport_reactPerDistance.empty:
            transport_reactPerDistance.round(4).to_dat(
                f"{self.scen_dir}/transport_reactPerDistance.dat"
            )

        transport_techParam = merge_dfs(self.list_transport_techParam)
        if not transport_techParam.empty:
            transport_techParam.round(4).to_dat(
                f"{self.scen_dir}/transport_techParam.dat"
            )

        return {
            "transport_techParam": transport_techParam,
            "transport_gridSegments": transport_gridSegments,
        }

    # %%
    # sets derived from parameters
    def __write_derived_set_activities(self, dfs_converter):
        activities = []

        # set_activities.dat
        if not dfs_converter["converter_coefficient"].empty:
            activities = dfs_converter["converter_coefficient"].index.get_level_values(
                2
            )
            activities = sorted(list(set(activities)))

            with open(f"{self.scen_dir}/set_activities.dat", "w") as f:
                for i in activities:
                    f.write("{}\n".format(i))

    def __write_derived_set_commodities(self, dfs_converter, dfs_indicator):
        commodities = []

        # set_commodities.dat
        if not dfs_converter["converter_coefficient"].empty:
            commodities += (
                dfs_converter["converter_coefficient"]
                .index.get_level_values(3)
                .to_list()
            )

        if not dfs_indicator["accounting_sourcesinkFlow"].empty:
            commodities += (
                dfs_indicator["accounting_sourcesinkFlow"]
                .index.get_level_values(4)
                .to_list()
            )

        commodities = sorted(list(set(commodities)))

        if len(commodities) > 0:  # only write file if there are indicators
            with open(f"{self.scen_dir}/set_commodities.dat", "w") as f:
                for i in commodities:
                    f.write("{}\n".format(i))

    def __write_derived_set_converter_techs(self, dfs_converter):
        converter_techs = []

        # set_converter_techs.dat
        if not dfs_converter["converter_capacityParam"].empty:
            converter_techs = dfs_converter[
                "converter_capacityParam"
            ].index.get_level_values(2)
            converter_techs = sorted(list(set(converter_techs)))

            with open(f"{self.scen_dir}/set_converter_techs.dat", "w") as f:
                for i in converter_techs:
                    f.write("{}\n".format(i))

    def __write_derived_set_gridsegments(self, dfs_transport):
        gridsegments = []

        # set_gridsegments.dat
        if not dfs_transport["transport_gridSegments"].empty:
            gridsegments = dfs_transport[
                "transport_gridSegments"
            ].index.get_level_values(0)
            gridsegments = sorted(list(set(gridsegments)))

            with open(f"{self.scen_dir}/set_gridsegments.dat", "w") as f:
                for i in gridsegments:
                    f.write("{}\n".format(i))

    def __write_derived_set_indicators(self, dfs_indicator):
        indicators = []

        # set_indicators.dat
        if not dfs_indicator["accounting_perIndicator"].empty:
            indicators += (
                dfs_indicator["accounting_perIndicator"]
                .index.get_level_values(0)
                .to_list()
            )
            indicators += (
                dfs_indicator["accounting_perIndicator"]
                .index.get_level_values(1)
                .to_list()
            )

        if not dfs_indicator["accounting_converterActivity"].empty:
            indicators += (
                dfs_indicator["accounting_converterActivity"]
                .index.get_level_values(0)
                .to_list()
            )

        if not dfs_indicator["accounting_indicatorBounds"].empty:
            indicators += (
                dfs_indicator["accounting_indicatorBounds"]
                .index.get_level_values(2)
                .to_list()
            )

        if not dfs_indicator["accounting_indicatorBounds_links"].empty:
            indicators += (
                dfs_indicator["accounting_indicatorBounds_links"]
                .index.get_level_values(2)
                .to_list()
            )

        if not dfs_indicator["accounting_converterStartup"].empty:
            indicators += (
                dfs_indicator["accounting_converterStartup"]
                .index.get_level_values(0)
                .to_list()
            )

        if not dfs_indicator["accounting_converterUnits"].empty:
            indicators += (
                dfs_indicator["accounting_converterUnits"]
                .index.get_level_values(0)
                .to_list()
            )

        if not dfs_indicator["accounting_sourcesinkFlow"].empty:
            indicators += (
                dfs_indicator["accounting_sourcesinkFlow"]
                .index.get_level_values(0)
                .to_list()
            )

        indicators = sorted(list(set(indicators)))

        if len(indicators) > 0:  # only write file if there are indicators
            with open(f"{self.scen_dir}/set_indicators.dat", "w") as f:
                for i in indicators:
                    f.write("{}\n".format(i))

    def __write_derived_set_sourcesink_techs(self, dfs_sourcesink):
        sourcesink_techs = []

        # set_sourcesink_techs.dat
        if not dfs_sourcesink["sourcesink_config"].empty:
            sourcesink_techs = dfs_sourcesink[
                "sourcesink_config"
            ].index.get_level_values(2)
            sourcesink_techs = sorted(list(set(sourcesink_techs)))

            with open(f"{self.scen_dir}/set_sourcesink_techs.dat", "w") as f:
                for i in sourcesink_techs:
                    f.write("{}\n".format(i))

    def __write_derived_set_storage_techs(self, dfs_storage):
        storage_techs = []

        # set_storage_techs.dat
        if not dfs_storage["storage_reservoirParam"].empty:
            storage_techs = dfs_storage[
                "storage_reservoirParam"
            ].index.get_level_values(2)
            storage_techs = sorted(list(set(storage_techs)))

            with open(f"{self.scen_dir}/set_storage_techs.dat", "w") as f:
                for i in storage_techs:
                    f.write("{}\n".format(i))

    def __write_derived_set_transport_techs(self, dfs_transport):
        transport_techs = []

        # set_transport_techs.dat
        if not dfs_transport["transport_techParam"].empty:
            transport_techs = dfs_transport[
                "transport_techParam"
            ].index.get_level_values(0)
            transport_techs = sorted(list(set(transport_techs)))

            with open(f"{self.scen_dir}/set_transport_techs.dat", "w") as f:
                for i in transport_techs:
                    f.write("{}\n".format(i))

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
        """Function to run REMix model

        Args:

            scendir (str):
                instruction to look for *.dat files in a specific directory. Defaults to ".".

            resultfile (str):
                name of results file. Defaults to "remix".

            lo (int):
                "log option" of GAMS; ensures that the output from GAMS will be visible in the terminal (`lo=4` will write
                out a log file). Defaults to "3".

            names (binary):
                instruction to give out actual variable names in case of error. Defaults to "0".

            postcalc (binary):
                instruction to do a post-calculation. Defaults to "1".

            roundts (binary):
                instruction to automatically round after-comma digits in large profile files where necessary to
                successfully read them in. Defaults to "1".

        example usage:
            run_remix(datadir="./data", resultfile="results", names=1)
        """
        run_remix(
            datadir=self.scen_dir,
            scendir=scendir,
            resultfile=resultfile,
            lo=lo,
            names=names,
            postcalc=postcalc,
            roundts=roundts,
            keep=keep,
            **kwargs,
        )
