# %% [markdown]
# # Classes and functions to handle model input data

# %%
# go into branch "packaged" of miso-tools on https://gitlab.dlr.de/miso/miso-tools
# activate your environment and do:
# pip install .
from misotools.misoio import merge_dfs, concat_ts

# %% [markdown]
# ## Initialising lists for REMix structure
class REMixStructure:
    """This class sets up all lists necessary to build a full energy system model
    in REMix as empty lists. These are used in the model-building process to collect
    data in Pandas DataFrame format. Not all of these lists need to be filled to get
    a functional REMix model.
    """

    def __init__(self):
        # initialising empty lists to fill with Pandas DataFrames, i.e. the model data
        self.config = None
        self.df_nodesAggr = None
        self.nodesData = None
        self.nodesModel = self.nodesData
        self.scen_dir = "./data/"
        self.years = []
        self.yearsToCalc = []
        self.list_converter_units = []
        self.list_converter_techs = []
        self.list_converter_coef = []
        self.list_converter_coef_profile = []
        self.list_converter_activity_profile = []
        self.list_indicators_bounds = []
        self.list_indicators_bounds_lines = []
        self.list_indicators_convStartup = []
        self.list_indicators_perAct = []
        self.list_indicators_perConv = []
        self.list_indicators_perDistance = []
        self.list_indicators_perIndicator = []
        self.list_indicators_perLine = []
        self.list_indicators_perSourceSink = []
        self.list_indicators_perStor = []
        self.list_sourcesink_asum = []
        self.list_sourcesink_cfg = []
        self.list_sourcesink_ts = []
        self.list_storage_units = []
        self.list_storage_techs = []
        self.list_storage_size = []
        self.list_transport_coef = []
        self.list_transport_coefPerDist = []
        self.list_transport_coefPerFlow = []
        self.list_transport_distance = []
        self.list_transport_gridseg = []
        self.list_transport_lines = []
        self.list_transport_linkStartEnd = []
        self.list_transport_reactance = []
        self.list_transport_techs = []


# %% [markdown]
# ## DataFrames to *.dat files

# TODO: Questions to Ben:
# 5. How to rename all techs and commodities in model_data?


class REMixDatFiles:
    """This class writes the model data collected in the REMixStructure object to *.dat files.
    These serve as input for the GAMS optimisation model.
    """

    def __init__(self, model_data, write_all=True):
        """Args:
        model_data (REMixStructure object)
        """
        if not write_all:
            print("This is interesting. What do you want me to do now instead?")
        else:
            self.write_all(model_data)

    def give_custom_names(self, model_data):
        """Rename technologies and commodities according to user specifications
        set in config.yaml.
        """
        # rename all techs and commodities in model_data according to usr specifications
        # TODO
        # model_data.config["commodityyNames"] -> user-defined names for commodities
        # model_data.config["technologyNames"] -> user-defined names for technologies
        return model_data
        # return model_data_renamed

    def write_independent_sets_and_mapping(self, model_data):
        # sets and aggregation mapping
        model_data.df_nodesAggr.to_dat(
            f"{model_data.scen_dir}map_aggregateNodesModel.dat"
        )

        with open(f"{model_data.scen_dir}set_nodesData.dat", "w") as f:
            for i in model_data.nodesData:
                f.write("{}\n".format(i))

        with open(f"{model_data.scen_dir}set_nodesModel.dat", "w") as f:
            for i in model_data.nodesModel:
                f.write("{}\n".format(i))

        with open(f"{model_data.scen_dir}set_nodesModelSel.dat", "w") as f:
            for i in model_data.nodesModel:
                f.write("{}\n".format(i))

        with open(f"{model_data.scen_dir}set_years.dat", "w") as f:
            for i in model_data.years:
                f.write("{}\n".format(i))

        with open(f"{model_data.scen_dir}set_yearsSel.dat", "w") as f:
            for i in model_data.yearsToCalc:
                f.write("{}\n".format(i))

    def write_converter_parameters(self, model_data):
        # converter parameters
        df_converter_activity_profile = merge_dfs(
            model_data.list_converter_activity_profile
        )
        df_converter_activity_profile.round(4).to_dat(
            f"{model_data.scen_dir}converter_activityProfile.dat"
        )

        df_converter_units = merge_dfs(model_data.list_converter_units)
        df_converter_units.round(3).to_dat(
            f"{model_data.scen_dir}converter_capacityParam.dat"
        )

        df_converter_coefficient = merge_dfs(model_data.list_converter_coef)
        df_converter_coefficient.round(3).to_dat(
            f"{model_data.scen_dir}converter_coefficient.dat"
        )

        df_converter_coefficient_profile = merge_dfs(
            model_data.list_converter_coef_profile
        )
        df_converter_coefficient_profile.round(4).to_dat(
            f"{model_data.scen_dir}converter_coefficientProfile.dat"
        )

        df_converter_tech = merge_dfs(model_data.list_converter_techs)
        df_converter_tech.round(3).to_dat(
            f"{model_data.scen_dir}converter_techParam.dat"
        )

        return {
            "df_converter_coefficient": df_converter_coefficient,
            "df_converter_units": df_converter_units,
        }

    def write_indicator_parameters(self, model_data):
        # indicator parameters
        df_indicators_act = merge_dfs(model_data.list_indicators_perAct)
        df_indicators_act.round(3).to_dat(
            f"{model_data.scen_dir}accounting_converterActivity.dat"
        )

        df_indicators_convStartup = merge_dfs(model_data.list_indicators_convStartup)
        df_indicators_convStartup.round(3).to_dat(
            f"{model_data.scen_dir}accounting_converterStartup.dat"
        )

        df_indicators_convunits = merge_dfs(model_data.list_indicators_perConv)
        df_indicators_convunits.round(3).to_dat(
            f"{model_data.scen_dir}accounting_converterUnits.dat"
        )

        df_indicators_bounds = merge_dfs(model_data.list_indicators_bounds)
        df_indicators_bounds.round(3).to_dat(
            f"{model_data.scen_dir}accounting_indicatorBounds.dat"
        )

        df_indicators_bounds_lines = merge_dfs(model_data.list_indicators_bounds_lines)
        df_indicators_bounds_lines.round(3).to_dat(
            f"{model_data.scen_dir}accounting_indicatorBoundsLines.dat"
        )

        df_accounting_ind = merge_dfs(model_data.list_indicators_perIndicator)
        df_accounting_ind.round(3).to_dat(
            f"{model_data.scen_dir}accounting_perIndicator.dat"
        )

        df_indicators_sourcesink = merge_dfs(model_data.list_indicators_perSourceSink)
        df_indicators_sourcesink.round(3).to_dat(
            f"{model_data.scen_dir}accounting_sourcesinkFlow.dat"
        )

        df_indicators_storunits = merge_dfs(model_data.list_indicators_perStor)
        df_indicators_storunits.round(3).to_dat(
            f"{model_data.scen_dir}accounting_storageUnits.dat"
        )

        df_indicators_distance = merge_dfs(model_data.list_indicators_perDistance)
        df_indicators_distance.round(3).to_dat(
            f"{model_data.scen_dir}accounting_transportDistance.dat"
        )

        df_indicators_lines = merge_dfs(model_data.list_indicators_perLine)
        df_indicators_lines.round(3).to_dat(
            f"{model_data.scen_dir}accounting_transportLines.dat"
        )

        return {
            "df_accounting_ind": df_accounting_ind,
            "df_indicators_sourcesink": df_indicators_sourcesink,
            "df_indicators_act": df_indicators_act,
            "df_indicators_bounds": df_indicators_bounds,
            "df_indicators_bounds_lines": df_indicators_bounds_lines,
            "df_indicators_convStartup": df_indicators_convStartup,
            "df_indicators_convunits": df_indicators_convunits,
        }

    def write_sourcesink_parameters(self, model_data):
        # source-sink parameters
        df_sourcesink_asum = merge_dfs(model_data.list_sourcesink_asum)
        df_sourcesink_asum.round(3).to_dat(
            f"{model_data.scen_dir}sourcesink_annualSum.dat"
        )

        df_sourcesink_cfg = merge_dfs(model_data.list_sourcesink_cfg)
        df_sourcesink_cfg.round(3).to_dat(f"{model_data.scen_dir}sourcesink_config.dat")

        df_sourcesink_ts = concat_ts(model_data.list_sourcesink_ts)
        df_sourcesink_ts.round(3).to_dat(
            f"{model_data.scen_dir}sourcesink_timeSeries.dat"
        )

        return {"df_sourcesink_cfg": df_sourcesink_cfg}

    def write_storage_parameters(self, model_data):
        # storage parameters
        df_storage_size = merge_dfs(model_data.list_storage_size)
        df_storage_size.round(3).to_dat(f"{model_data.scen_dir}storage_sizeParam.dat")

        df_storage_techs = merge_dfs(model_data.list_storage_techs)
        df_storage_techs.round(3).to_dat(f"{model_data.scen_dir}storage_techParam.dat")

        df_storage_units = merge_dfs(model_data.list_storage_units)
        df_storage_units.round(3).to_dat(
            f"{model_data.scen_dir}storage_reservoirParam.dat"
        )

        return {"df_storage_units": df_storage_units}

    def write_transport_parameters(self, model_data):
        # transport parameters

        # # corridor parameters
        df_transport_distance = merge_dfs(model_data.list_transport_distance)
        df_transport_distance.round(3).to_dat(
            f"{model_data.scen_dir}transport_distanceParam.dat"
        )

        df_link_map = merge_dfs(model_data.list_transport_linkStartEnd)
        df_link_map.round(3).to_dat(f"{model_data.scen_dir}transport_linkStartEnd.dat")

        links = sorted(list(set(df_link_map.index.get_level_values(0))))
        with open(f"{model_data.scen_dir}set_linksData.dat", "w") as f:
            for i in links:
                f.write("{}\n".format(i))

        # # network parameters
        df_transport_coefficient = merge_dfs(model_data.list_transport_coef)
        df_transport_coefficient.round(3).to_dat(
            f"{model_data.scen_dir}transport_coefficient.dat"
        )

        df_transport_coefPerDist = merge_dfs(model_data.list_transport_coefPerDist)
        df_transport_coefPerDist.round(3).to_dat(
            f"{model_data.scen_dir}transport_coefPerDistance.dat"
        )

        df_transport_coefPerFlow = merge_dfs(model_data.list_transport_coefPerFlow)
        df_transport_coefPerFlow.round(3).to_dat(
            f"{model_data.scen_dir}transport_coefPerFlow.dat"
        )

        df_transport_gridsegment = merge_dfs(model_data.list_transport_gridseg)
        df_transport_gridsegment.round(3).to_dat(
            f"{model_data.scen_dir}transport_gridSegments.dat"
        )

        df_transport_cap = merge_dfs(model_data.list_transport_lines)
        df_transport_cap.round(3).to_dat(
            f"{model_data.scen_dir}transport_linesParam.dat"
        )

        df_transport_reactance = merge_dfs(model_data.list_transport_reactance)
        df_transport_reactance.round(3).to_dat(
            f"{model_data.scen_dir}transport_reactPerDistance.dat"
        )

        df_transport_tech = merge_dfs(model_data.list_transport_techs)
        df_transport_tech.round(3).to_dat(
            f"{model_data.scen_dir}transport_techParam.dat"
        )

        return {
            "df_transport_tech": df_transport_tech,
            "df_transport_gridsegment": df_transport_gridsegment,
        }

    # %%
    # sets derived from parameters
    def write_derived_set_activities(self, model_data, dfs_converter):
        activities = []

        # set_activities.dat
        if not dfs_converter["df_converter_coefficient"].empty:
            activities = sorted(
                list(
                    set(
                        dfs_converter[
                            "df_converter_coefficient"
                        ].index.get_level_values(2)
                    )
                )
            )

        with open(f"{model_data.scen_dir}set_activities.dat", "w") as f:
            for i in activities:
                f.write("{}\n".format(i))

    def write_derived_set_commodities(self, model_data, dfs_converter, dfs_indicator):
        commodities = []

        # set_commodities.dat
        if not dfs_converter["df_converter_coefficient"].empty:
            commodities = sorted(
                list(
                    set(
                        commodities
                        + list(
                            dfs_converter[
                                "df_converter_coefficient"
                            ].index.get_level_values(3)
                        )
                    )
                )
            )

        if not dfs_indicator["df_indicators_sourcesink"].empty:
            commodities = sorted(
                list(
                    set(
                        commodities
                        + list(
                            dfs_indicator[
                                "df_indicators_sourcesink"
                            ].index.get_level_values(3)
                        )
                    )
                )
            )

        with open(f"{model_data.scen_dir}set_commodities.dat", "w") as f:
            for i in commodities:
                f.write("{}\n".format(i))

    def write_derived_set_converter_techs(self, model_data, dfs_converter):
        converter_techs = []

        # set_converter_techs.dat
        if not dfs_converter["df_converter_units"].empty:
            converter_techs = sorted(
                list(set(dfs_converter["df_converter_units"].index.get_level_values(2)))
            )

        with open(f"{model_data.scen_dir}set_converter_techs.dat", "w") as f:
            for i in converter_techs:
                f.write("{}\n".format(i))

    def write_derived_set_gridsegments(self, model_data, dfs_transport):
        grid_segments = []

        # set_gridsegments.dat
        if not dfs_transport["df_transport_gridsegment"].empty:
            grid_segments = sorted(
                list(set(dfs_transport["df_transport_gridsegment"].index.get_level_values(0)))
            )

        with open(f"{model_data.scen_dir}set_gridsegments.dat", "w") as f:
            for i in grid_segments:
                f.write("{}\n".format(i))

    def write_derived_set_indicators(self, model_data, dfs_indicator):
        indicators = []

        # set_indicators.dat
        if not dfs_indicator["df_accounting_ind"].empty:
            indicators = sorted(
                list(
                    set(indicators + list(dfs_indicator["df_accounting_ind"].index.get_level_values(0)))
                )
            )
            indicators = sorted(
                list(
                    set(indicators + list(dfs_indicator["df_accounting_ind"].index.get_level_values(1)))
                )
            )

        if not dfs_indicator["df_indicators_act"].empty:
            indicators = sorted(
                list(
                    set(indicators + list(dfs_indicator["df_indicators_act"].index.get_level_values(0)))
                )
            )

        if not dfs_indicator["df_indicators_bounds"].empty:
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(dfs_indicator["df_indicators_bounds"].index.get_level_values(2))
                    )
                )
            )

        if not dfs_indicator["df_indicators_bounds_lines"].empty:
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(dfs_indicator["df_indicators_bounds_lines"].index.get_level_values(2))
                    )
                )
            )

        if not dfs_indicator["df_indicators_convStartup"].empty:
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(dfs_indicator["df_indicators_convStartup"].index.get_level_values(0))
                    )
                )
            )

        if not dfs_indicator["df_indicators_convunits"].empty:
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(dfs_indicator["df_indicators_convunits"].index.get_level_values(0))
                    )
                )
            )

        if not dfs_indicator["df_indicators_sourcesink"].empty:
            indicators = sorted(
                list(
                    set(
                        indicators
                        + list(dfs_indicator["df_indicators_sourcesink"].index.get_level_values(0))
                    )
                )
            )

        with open(f"{model_data.scen_dir}set_indicators.dat", "w") as f:
            for i in indicators:
                f.write("{}\n".format(i))

    def write_derived_set_sourcesink_techs(self, model_data, dfs_sourcesink):
        sourcesink_techs = []

        # set_sourcesink_techs.dat
        if not dfs_sourcesink["df_sourcesink_cfg"].empty:
            sourcesink_techs = sorted(
                list(set(dfs_sourcesink["df_sourcesink_cfg"].index.get_level_values(2)))
            )

        with open(f"{model_data.scen_dir}set_sourcesink_techs.dat", "w") as f:
            for i in sourcesink_techs:
                f.write("{}\n".format(i))

    def write_derived_set_storage_techs(self, model_data, dfs_storage):
        storage_techs = []

        # set_storage_techs.dat
        if not dfs_storage["df_storage_units"].empty:
            storage_techs = sorted(
                list(set(dfs_storage["df_storage_units"].index.get_level_values(2)))
            )

        with open(f"{model_data.scen_dir}set_storage_techs.dat", "w") as f:
            for i in storage_techs:
                f.write("{}\n".format(i))

    def write_derived_set_transport_techs(self, model_data, dfs_transport):
        transport_techs = []

        # set_transport_techs.dat
        if not dfs_transport["df_transport_tech"].empty:
            transport_techs = sorted(
                list(set(dfs_transport["df_transport_tech"].index.get_level_values(0)))
            )

        with open(f"{model_data.scen_dir}set_transport_techs.dat", "w") as f:
            for i in transport_techs:
                f.write("{}\n".format(i))

    def write_all(self, model_data):
        model_data_customNames = self.give_custom_names(model_data)
        self.write_independent_sets_and_mapping(model_data_customNames)
        dfs_converter = self.write_converter_parameters(model_data_customNames)
        dfs_indicator = self.write_indicator_parameters(model_data_customNames)
        dfs_sourcesink = self.write_sourcesink_parameters(model_data_customNames)
        dfs_storage = self.write_storage_parameters(model_data_customNames)
        dfs_transport = self.write_transport_parameters(model_data_customNames)
        self.write_derived_set_activities(model_data_customNames, dfs_converter)
        self.write_derived_set_commodities(model_data_customNames, dfs_converter, dfs_indicator)
        self.write_derived_set_converter_techs(model_data_customNames, dfs_converter)
        self.write_derived_set_gridsegments(model_data_customNames, dfs_transport)
        self.write_derived_set_indicators(model_data_customNames, dfs_indicator)
        self.write_derived_set_sourcesink_techs(model_data_customNames, dfs_sourcesink)
        self.write_derived_set_storage_techs(model_data, dfs_storage)
        self.write_derived_set_transport_techs(model_data_customNames, dfs_transport)
