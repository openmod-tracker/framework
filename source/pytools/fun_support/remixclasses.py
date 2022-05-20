# %% [markdown]
# # Classes and functions to handle model input data

# %%
# import dependencies
import os
from evaltools import read_dat, merge_dfs, concat_ts

# %% [markdown]
# ## Initializing lists for REMix structure
class REMixStructure:
    """This class sets up all lists necessary to build a full energy system model
    in REMix as empty lists. These are used in the model-building process to collect
    data in Pandas DataFrame format. Not all of these lists need to be filled to get
    a functional REMix model.
    """

    def __init__(self):
        # initializing empty lists to fill with Pandas DataFrames, i.e. the model data
        self.config = None
        self.scen_dir = "./data"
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
        # self.list_converter_outageProfile = []  # resilience feature (not yet tested)
        self.list_converter_techParam = []
        # self.list_nodesAcc = []  # accounting nodes feature (not yet tested)
        self.list_nodesAggr = []
        self.list_nodesData = []
        self.list_nodesModel = self.list_nodesData
        self.list_sourcesink_annualSum = []
        self.list_sourcesink_config = []
        self.list_sourcesink_timeSeries = []
        self.list_storage_levelProfile = []
        self.list_storage_reservoirParam = []
        self.list_storage_sizeParam = []
        self.list_storage_techParam = []
        self.list_transport_coefficient = []
        self.list_transport_coefPerDistance = []
        self.list_transport_coefPerFlow = []
        self.list_transport_distanceParam = []
        self.list_transport_gridSegments = []
        self.list_transport_linesParam = []
        self.list_transport_linkStartEnd = []
        # self.list_transport_outageProfile = []  # resilience feature (not yet tested)
        self.list_transport_reactPerDistance = []
        self.list_transport_techParam = []
        self.list_years = []
        self.list_yearsToCalc = []

    def attributes(self):
        return list(self.__dict__.keys())

    def content(self):
        return self.__dict__

    def data_attributes(self):
        return [
            lst_name for lst_name in self.attributes() if lst_name.startswith("list_")
        ]

    def methods(self):
        return list(
            set(dir(self)) - set(self.attributes()) - set(self.private_methods())
        )

    def private_methods(self):
        return [method for method in dir(self) if method.startswith("__")]


# %% [markdown]
# ## DataFrames to *.dat files

# %%
class REMixStructure2DatFiles:
    """This class writes the model data collected in the REMixStructure object to *.dat files.
    These serve as input for the GAMS optimization model.
    """

    def __call__(self, model_data, write_all=True):
        """Args:
        model_data (REMixStructure object)

        write_all (method of this class)

        Example usage:
            m = REMixStructure()
            *(fill REMixStructure)*
            write_remix_dat_files = REMixDatFiles()
            write_remix_dat_files(m)
        """
        if not write_all:
            print("This is interesting. What do you want me to do instead?")
        else:
            self.write_all(model_data)

    def __give_custom_names(self, model_data):
        """Rename technologies and commodities according to user specifications
        set in config.yaml.
        """
        # rename all techs and commodities in model_data according to usr specifications
        # TODO
        # model_data.config["commodityNames"] -> user-defined names for commodities
        # model_data.config["technologyNames"] -> user-defined names for technologies
        return model_data
        # return model_data_renamed

    def __write_independent_sets_and_mapping(self, model_data):
        # sets and aggregation mapping, basis for all models
        model_data.list_nodesAggr.to_dat(
            f"{model_data.scen_dir}/map_aggregateNodesModel.dat"
        )

        with open(f"{model_data.scen_dir}/set_nodesData.dat", "w") as f:
            for i in model_data.list_nodesData:
                f.write("{}\n".format(i))

        with open(f"{model_data.scen_dir}/set_nodesModel.dat", "w") as f:
            for i in model_data.list_nodesModel:
                f.write("{}\n".format(i))

        with open(f"{model_data.scen_dir}/set_nodesModelSel.dat", "w") as f:
            for i in model_data.list_nodesModel:
                f.write("{}\n".format(i))

        with open(f"{model_data.scen_dir}/set_years.dat", "w") as f:
            for i in model_data.list_years:
                f.write("{}\n".format(i))

        with open(f"{model_data.scen_dir}/set_yearsSel.dat", "w") as f:
            for i in model_data.list_yearsToCalc:
                f.write("{}\n".format(i))

        # # accounting nodes feature (not yet tested)
        # if not list_nodesAcc.empty:
        #     model_data.list_nodesAcc.to_dat(f"{model_data.scen_dir}/map_accNodes.dat")
#
        #     with open(f"{model_data.scen_dir}/set_accNodes.dat", "w") as f:
        #         for i in model_data.list_accNodes:
        #             f.write("{}\n".format(i))

    def __write_converter_parameters(self, model_data):
        # converter parameters
        converter_activityProfile = merge_dfs(model_data.list_converter_activityProfile)
        converter_activityProfile.round(4).to_dat(
            f"{model_data.scen_dir}/converter_activityProfile.dat"
        )

        converter_capacityParam = merge_dfs(model_data.list_converter_capacityParam)
        if not converter_capacityParam.empty:
            converter_capacityParam.round(3).to_dat(
                f"{model_data.scen_dir}/converter_capacityParam.dat"
            )

        converter_coefficient = merge_dfs(model_data.list_converter_coefficient)
        if not converter_coefficient.empty:
            converter_coefficient.round(3).to_dat(
                f"{model_data.scen_dir}/converter_coefficient.dat"
            )

        converter_coefficientProfile = merge_dfs(
            model_data.list_converter_coefficientProfile
        )
        if not converter_coefficientProfile.empty:
            converter_coefficientProfile.round(4).to_dat(
                f"{model_data.scen_dir}/converter_coefficientProfile.dat"
            )

        converter_techParam = merge_dfs(model_data.list_converter_techParam)
        if not converter_techParam.empty:
            converter_techParam.round(3).to_dat(
                f"{model_data.scen_dir}/converter_techParam.dat"
            )

        # # resilience feature
        # converter_outageProfile = merge_dfs(model_data.list_converter_outageProfile)
        # if not converter_outageProfile.empty:
        #     converter_outageProfile.round(3).to_dat(
        #         f"{model_data.scen_dir}/converter_outageProfile.dat"
        #     )

        return {
            "converter_coefficient": converter_coefficient,
            "converter_capacityParam": converter_capacityParam,
            # "converter_outageProfile": converter_outageProfile,  # resilience feature
        }

    def __write_indicator_parameters(self, model_data):
        # indicator parameters
        accounting_converterActivities = merge_dfs(
            model_data.list_accounting_converterActivity
        )
        if not accounting_converterActivities.empty:
            accounting_converterActivities.round(3).to_dat(
                f"{model_data.scen_dir}/accounting_converterActivity.dat"
            )

        accounting_converterStartup = merge_dfs(
            model_data.list_accounting_converterStartup
        )
        if not accounting_converterStartup.empty:
            accounting_converterStartup.round(3).to_dat(
                f"{model_data.scen_dir}/accounting_converterStartup.dat"
            )

        accounting_converterUnits = merge_dfs(model_data.list_accounting_converterUnits)
        if not accounting_converterUnits.empty:
            accounting_converterUnits.round(3).to_dat(
                f"{model_data.scen_dir}/accounting_converterUnits.dat"
            )

        accounting_indicatorBounds = merge_dfs(
            model_data.list_accounting_indicatorBounds
        )
        if not accounting_indicatorBounds.empty:
            accounting_indicatorBounds.round(3).to_dat(
                f"{model_data.scen_dir}/accounting_indicatorBounds.dat"
            )

        accounting_indicatorBounds_links = merge_dfs(
            model_data.list_accounting_indicatorBounds_links
        )
        if not accounting_indicatorBounds_links.empty:
            accounting_indicatorBounds_links.round(3).to_dat(
                f"{model_data.scen_dir}/accounting_indicatorBounds_links.dat"
            )

        accounting_perIndicator = merge_dfs(model_data.list_accounting_perIndicator)
        if not accounting_perIndicator.empty:
            accounting_perIndicator.round(3).to_dat(
                f"{model_data.scen_dir}/accounting_perIndicator.dat"
            )

        accounting_sourcesinkFlow = merge_dfs(model_data.list_accounting_sourcesinkFlow)
        if not accounting_sourcesinkFlow.empty:
            accounting_sourcesinkFlow.round(3).to_dat(
                f"{model_data.scen_dir}/accounting_sourcesinkFlow.dat"
            )

        accounting_storageUnits = merge_dfs(model_data.list_accounting_storageUnits)
        if not accounting_storageUnits.empty:
            accounting_storageUnits.round(3).to_dat(
                f"{model_data.scen_dir}/accounting_storageUnits.dat"
            )

        accounting_transportDistance = merge_dfs(
            model_data.list_accounting_transportDistance
        )
        if not accounting_transportDistance.empty:
            accounting_transportDistance.round(3).to_dat(
                f"{model_data.scen_dir}/accounting_transportDistance.dat"
            )

        accounting_transportLines = merge_dfs(model_data.list_accounting_transportLines)
        if not accounting_transportLines.empty:
            accounting_transportLines.round(3).to_dat(
                f"{model_data.scen_dir}/accounting_transportLines.dat"
            )

        return {
            "accounting_converterActivities": accounting_converterActivities,
            "accounting_converterStartup": accounting_converterStartup,
            "accounting_converterUnits": accounting_converterUnits,
            "accounting_indicatorBounds": accounting_indicatorBounds,
            "accounting_indicatorBounds_links": accounting_indicatorBounds_links,
            "accounting_perIndicator": accounting_perIndicator,
            "accounting_sourcesinkFlow": accounting_sourcesinkFlow,
        }

    def __write_sourcesink_parameters(self, model_data):
        # source-sink parameters
        sourcesink_annualSum = merge_dfs(model_data.list_sourcesink_annualSum)
        if not sourcesink_annualSum.empty:
            sourcesink_annualSum.round(3).to_dat(
                f"{model_data.scen_dir}/sourcesink_annualSum.dat"
            )

        sourcesink_config = merge_dfs(model_data.list_sourcesink_config)
        if not sourcesink_config.empty:
            sourcesink_config.round(3).to_dat(
                f"{model_data.scen_dir}/sourcesink_config.dat"
            )

        sourcesink_timeSeries = concat_ts(model_data.list_sourcesink_timeSeries)
        if not sourcesink_timeSeries.empty:
            sourcesink_timeSeries.round(3).to_dat(
                f"{model_data.scen_dir}/sourcesink_timeSeries.dat"
            )

        return {"sourcesink_config": sourcesink_config}

    def __write_storage_parameters(self, model_data):
        # storage parameters
        storage_levelProfile = merge_dfs(model_data.list_storage_levelProfile)
        if not storage_levelProfile.empty:
            storage_levelProfile.round(3).to_dat(
                f"{model_data.scen_dir}/storage_levelProfile.dat"
            )

        storage_reservoirParam = merge_dfs(model_data.list_storage_reservoirParam)
        if not storage_reservoirParam.empty:
            storage_reservoirParam.round(3).to_dat(
                f"{model_data.scen_dir}/storage_reservoirParam.dat"
            )

        storage_sizeParam = merge_dfs(model_data.list_storage_sizeParam)
        if not storage_sizeParam.empty:
            storage_sizeParam.round(3).to_dat(
                f"{model_data.scen_dir}/storage_sizeParam.dat"
            )

        storage_techParam = merge_dfs(model_data.list_storage_techParam)
        if not storage_techParam.empty:
            storage_techParam.round(3).to_dat(
                f"{model_data.scen_dir}/storage_techParam.dat"
            )

        return {"storage_reservoirParam": storage_reservoirParam}

    def __write_transport_parameters(self, model_data):
        # transport parameters

        # # corridor parameters
        transport_distanceParam = merge_dfs(model_data.list_transport_distanceParam)
        if not transport_distanceParam.empty:
            transport_distanceParam.round(3).to_dat(
                f"{model_data.scen_dir}/transport_distanceParam.dat"
            )

        transport_linkStartEnd = merge_dfs(model_data.list_transport_linkStartEnd)
        if not transport_linkStartEnd.empty:
            transport_linkStartEnd.round(3).to_dat(
                f"{model_data.scen_dir}/transport_linkStartEnd.dat"
            )

            linksData = sorted(
                list(set(transport_linkStartEnd.index.get_level_values(0)))
            )
            with open(f"{model_data.scen_dir}/set_linksData.dat", "w") as f:
                for i in linksData:
                    f.write("{}\n".format(i))

        # # network parameters
        transport_coefficient = merge_dfs(model_data.list_transport_coefficient)
        if not transport_coefficient.empty:
            transport_coefficient.round(4).to_dat(
                f"{model_data.scen_dir}/transport_coefficient.dat"
            )

        transport_coefPerDistance = merge_dfs(model_data.list_transport_coefPerDistance)
        if not transport_coefPerDistance.empty:
            transport_coefPerDistance.round(4).to_dat(
                f"{model_data.scen_dir}/transport_coefPerDistance.dat"
            )

        transport_coefPerFlow = merge_dfs(model_data.list_transport_coefPerFlow)
        if not transport_coefPerFlow.empty:
            transport_coefPerFlow.round(4).to_dat(
                f"{model_data.scen_dir}/transport_coefPerFlow.dat"
            )

        transport_gridSegments = merge_dfs(model_data.list_transport_gridSegments)
        if not transport_gridSegments.empty:
            transport_gridSegments.round(3).to_dat(
                f"{model_data.scen_dir}/transport_gridSegments.dat"
            )

        transport_linesParam = merge_dfs(model_data.list_transport_linesParam)
        if not transport_linesParam.empty:
            transport_linesParam.round(3).to_dat(
                f"{model_data.scen_dir}/transport_linesParam.dat"
            )

        transport_reactPerDistance = merge_dfs(
            model_data.list_transport_reactPerDistance
        )
        if not transport_reactPerDistance.empty:
            transport_reactPerDistance.round(4).to_dat(
                f"{model_data.scen_dir}/transport_reactPerDistance.dat"
            )

        transport_techParam = merge_dfs(model_data.list_transport_techParam)
        if not transport_techParam.empty:
            transport_techParam.round(4).to_dat(
                f"{model_data.scen_dir}/transport_techParam.dat"
            )

        # # resilience feature
        # transport_outageProfile = merge_dfs(model_data.list_transport_outageProfile)
        # if not transport_outageProfile.empty:
        #     transport_outageProfile.round(4).to_dat(
        #         f"{model_data.scen_dir}/transport_outageProfile.dat"
        #     )

        return {
            "transport_techParam": transport_techParam,
            "transport_gridSegments": transport_gridSegments,
            # "transport_outageProfile": transport_outageProfile,  # resilience feature
        }

    # %%
    # sets derived from parameters
    def __write_derived_set_activities(self, model_data, dfs_converter):
        activities = []

        # set_activities.dat
        if not dfs_converter["converter_coefficient"].empty:
            activities = sorted(
                list(
                    set(
                        dfs_converter["converter_coefficient"].index.get_level_values(2)
                    )
                )
            )

            with open(f"{model_data.scen_dir}/set_activities.dat", "w") as f:
                for i in activities:
                    f.write("{}\n".format(i))

    def __write_derived_set_commodities(self, model_data, dfs_converter, dfs_indicator):
        commodities = []

        # set_commodities.dat
        if not dfs_converter["converter_coefficient"].empty:
            commodities = sorted(
                list(
                    set(
                        commodities
                        + list(
                            dfs_converter[
                                "converter_coefficient"
                            ].index.get_level_values(3)
                        )
                    )
                )
            )

        if not dfs_indicator["accounting_sourcesinkFlow"].empty:
            commodities = sorted(
                list(
                    set(
                        commodities
                        + list(
                            dfs_indicator[
                                "accounting_sourcesinkFlow"
                            ].index.get_level_values(3)
                        )
                    )
                )
            )

        if len(commodities) > 0:  # only write file if there are indicators
            with open(f"{model_data.scen_dir}/set_commodities.dat", "w") as f:
                for i in commodities:
                    f.write("{}\n".format(i))

    def __write_derived_set_converter_techs(self, model_data, dfs_converter):
        converter_techs = []

        # set_converter_techs.dat
        if not dfs_converter["converter_capacityParam"].empty:
            converter_techs = sorted(
                list(
                    set(
                        dfs_converter["converter_capacityParam"].index.get_level_values(
                            2
                        )
                    )
                )
            )

            with open(f"{model_data.scen_dir}/set_converter_techs.dat", "w") as f:
                for i in converter_techs:
                    f.write("{}\n".format(i))

    def __write_derived_set_gridsegments(self, model_data, dfs_transport):
        gridsegments = []

        # set_gridsegments.dat
        if not dfs_transport["transport_gridSegments"].empty:
            gridsegments = sorted(
                list(
                    set(
                        dfs_transport["transport_gridSegments"].index.get_level_values(
                            0
                        )
                    )
                )
            )

            with open(f"{model_data.scen_dir}/set_gridsegments.dat", "w") as f:
                for i in gridsegments:
                    f.write("{}\n".format(i))

    def __write_derived_set_indicators(self, model_data, dfs_indicator):
        indicators = []

        # set_indicators.dat
        if not dfs_indicator["accounting_perIndicator"].empty:
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(
                            dfs_indicator[
                                "accounting_perIndicator"
                            ].index.get_level_values(0)
                        )
                    )
                )
            )
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(
                            dfs_indicator[
                                "accounting_perIndicator"
                            ].index.get_level_values(1)
                        )
                    )
                )
            )

        if not dfs_indicator["accounting_converterActivities"].empty:
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(
                            dfs_indicator[
                                "accounting_converterActivities"
                            ].index.get_level_values(0)
                        )
                    )
                )
            )

        if not dfs_indicator["accounting_indicatorBounds"].empty:
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(
                            dfs_indicator[
                                "accounting_indicatorBounds"
                            ].index.get_level_values(2)
                        )
                    )
                )
            )

        if not dfs_indicator["accounting_indicatorBounds_links"].empty:
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(
                            dfs_indicator[
                                "accounting_indicatorBounds_links"
                            ].index.get_level_values(2)
                        )
                    )
                )
            )

        if not dfs_indicator["accounting_converterStartup"].empty:
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(
                            dfs_indicator[
                                "accounting_converterStartup"
                            ].index.get_level_values(0)
                        )
                    )
                )
            )

        if not dfs_indicator["accounting_converterUnits"].empty:
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(
                            dfs_indicator[
                                "accounting_converterUnits"
                            ].index.get_level_values(0)
                        )
                    )
                )
            )

        if not dfs_indicator["accounting_sourcesinkFlow"].empty:
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(
                            dfs_indicator[
                                "accounting_sourcesinkFlow"
                            ].index.get_level_values(0)
                        )
                    )
                )
            )

        if len(indicators) > 0:  # only write file if there are indicators
            with open(f"{model_data.scen_dir}/set_indicators.dat", "w") as f:
                for i in indicators:
                    f.write("{}\n".format(i))

    # def __write_derived_set_resilience_outages(
    #    self, model_data, dfs_converter, dfs_transport
    # ):
    #    outages = []
    #
    #    # set_resilience_outages.dat
    #    if not dfs_converter["converter_outageProfile"].empty:
    #        outages = sorted(
    #            list(
    #                set(
    #                    outages
    #                    + list(
    #                        dfs_converter[
    #                            "converter_outageProfile"
    #                        ].index.get_level_values(0)
    #                    )
    #                )
    #            )
    #        )
    #
    #    if not dfs_transport["transport_outageProfile"].empty:
    #        outages = sorted(
    #            list(
    #                set(
    #                    outages
    #                    + list(
    #                        dfs_transport[
    #                            "transport_outageProfile"
    #                        ].index.get_level_values(0)
    #                    )
    #                )
    #            )
    #        )
    #
    #    if len(outages) > 0:
    #        with open(f"{model_data.scen_dir}/set_resilience_outages.dat", "w") as f:
    #            for i in outages:
    #                f.write("{}\n".format(i))

    def __write_derived_set_sourcesink_techs(self, model_data, dfs_sourcesink):
        sourcesink_techs = []

        # set_sourcesink_techs.dat
        if not dfs_sourcesink["sourcesink_config"].empty:
            sourcesink_techs = sorted(
                list(set(dfs_sourcesink["sourcesink_config"].index.get_level_values(2)))
            )

            with open(f"{model_data.scen_dir}/set_sourcesink_techs.dat", "w") as f:
                for i in sourcesink_techs:
                    f.write("{}\n".format(i))

    def __write_derived_set_storage_techs(self, model_data, dfs_storage):
        storage_techs = []

        # set_storage_techs.dat
        if not dfs_storage["storage_reservoirParam"].empty:
            storage_techs = sorted(
                list(
                    set(dfs_storage["storage_reservoirParam"].index.get_level_values(2))
                )
            )

            with open(f"{model_data.scen_dir}/set_storage_techs.dat", "w") as f:
                for i in storage_techs:
                    f.write("{}\n".format(i))

    def __write_derived_set_transport_techs(self, model_data, dfs_transport):
        transport_techs = []

        # set_transport_techs.dat
        if not dfs_transport["transport_techParam"].empty:
            transport_techs = sorted(
                list(
                    set(dfs_transport["transport_techParam"].index.get_level_values(0))
                )
            )

            with open(f"{model_data.scen_dir}/set_transport_techs.dat", "w") as f:
                for i in transport_techs:
                    f.write("{}\n".format(i))

    def write_all(self, model_data):
        model_data_customNames = self.__give_custom_names(model_data)
        self.__write_independent_sets_and_mapping(model_data_customNames)
        dfs_converter = self.__write_converter_parameters(model_data_customNames)
        dfs_indicator = self.__write_indicator_parameters(model_data_customNames)
        dfs_sourcesink = self.__write_sourcesink_parameters(model_data_customNames)
        dfs_storage = self.__write_storage_parameters(model_data_customNames)
        dfs_transport = self.__write_transport_parameters(model_data_customNames)
        self.__write_derived_set_activities(model_data_customNames, dfs_converter)
        self.__write_derived_set_commodities(
            model_data_customNames, dfs_converter, dfs_indicator
        )
        self.__write_derived_set_converter_techs(model_data_customNames, dfs_converter)
        self.__write_derived_set_gridsegments(model_data_customNames, dfs_transport)
        self.__write_derived_set_indicators(model_data_customNames, dfs_indicator)
        self.__write_derived_set_sourcesink_techs(
            model_data_customNames, dfs_sourcesink
        )
        self.__write_derived_set_storage_techs(model_data, dfs_storage)
        self.__write_derived_set_transport_techs(model_data_customNames, dfs_transport)


# %% [markdown]
# ## *.dat files to REMixStructure object

# %%
class DatFiles2REMixStructure:
    """This class enables to read in a set of *.dat files in REMix format and transfers it into a REMixStructure object.
    This allows to build up on and easily extend an existing REMix model.

    Example usage:
        m = DatFiles2REMixStructure().read_all("./tutorial_01/data/")

    will give a filled REMixStructure object "m" that can be extended and/or (partially) overwritten.
    """

    def __init__(self):
        self.m = REMixStructure()

    def read_all(self, data_path):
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
            setattr(self.m, key, value)

        return self.m

    def __remove_index_names(self, df):
        """Function to remove the names of multi-indeces in Pandas DataFrames

        Args:
            df (Pandas DataFrame):
                any Pandas DataFrame with single or especially multi-index that
                have index names

        Returns:
            df (Pandas DataFrame):
                Pandas DataFrame without index names
        """
        df.index.names = ["" for _ in df.index.names]

        return df
