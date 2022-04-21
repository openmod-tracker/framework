# %% [markdown]
# # Function to handle input data

# %% [markdown]
# In this section all collected model parameters from the DataFrames are written to .dat files for use in the GAMS
# optimisation.

# %%
# go into branch "packaged" of miso-tools on https://gitlab.dlr.de/miso/miso-tools
# activate your environment and do:
# pip install .
from misotools.misoio import merge_dfs, concat_ts

# %% [markdown]
# ## DataFrames to *.dat files

# %%
def write_datFiles(**model_data):
    """This function formats all necessary data for the model and saves it into
    .dat files, which serve as input for the GAMS solver.

    Args:
        model_data ([keyword arguments]):
            all data and DataFrames defined in model.py to convert into GAMS format
    """
    # mapping of data from keyword arguments
    df_nodesAggr = model_data["df_nodesAggr"]
    nodesData = model_data["nodesData"]
    scen_dir = "." + model_data["scen_dir"]
    nodesModel = model_data["nodesModel"]
    years = model_data["years"]
    yearsToCalc = model_data["yearsToCalc"]
    list_converter_units = model_data["list_converter_units"]
    list_converter_techs = model_data["list_converter_techs"]
    list_converter_coef = model_data["list_converter_coef"]
    list_converter_coef_profile = model_data["list_converter_coef_profile"]
    list_converter_activity_profile = model_data["list_converter_activity_profile"]
    list_indicators_bounds = model_data["list_indicators_bounds"]
    list_indicators_bounds_lines = model_data["list_indicators_bounds_lines"]
    list_indicators_convStartup = model_data["list_indicators_convStartup"]
    list_indicators_perAct = model_data["list_indicators_perAct"]
    list_indicators_perConv = model_data["list_indicators_perConv"]
    list_indicators_perDistance = model_data["list_indicators_perDistance"]
    list_indicators_perIndicator = model_data["list_indicators_perIndicator"]
    list_indicators_perLine = model_data["list_indicators_perLine"]
    list_indicators_perSourceSink = model_data["list_indicators_perSourceSink"]
    list_indicators_perStor = model_data["list_indicators_perStor"]
    list_sourcesink_asum = model_data["list_sourcesink_asum"]
    list_sourcesink_cfg = model_data["list_sourcesink_cfg"]
    list_sourcesink_ts = model_data["list_sourcesink_ts"]
    list_storage_units = model_data["list_storage_units"]
    list_storage_techs = model_data["list_storage_techs"]
    list_storage_size = model_data["list_storage_size"]
    list_transport_coef = model_data["list_transport_coef"]
    list_transport_coefPerDist = model_data["list_transport_coefPerDist"]
    list_transport_coefPerFlow = model_data["list_transport_coefPerFlow"]
    list_transport_distance = model_data["list_transport_distance"]
    list_transport_gridseg = model_data["list_transport_gridseg"]
    list_transport_lines = model_data["list_transport_lines"]
    list_transport_linkStartEnd = model_data["list_transport_linkStartEnd"]
    list_transport_reactance = model_data["list_transport_reactance"]
    list_transport_techs = model_data["list_transport_techs"]

    # sets and aggregation mapping
    df_nodesAggr.to_dat(scen_dir + "map_aggregateNodesModel.dat")

    with open(scen_dir + "set_nodesData.dat", "w") as f:
        for i in nodesData:
            f.write("{}\n".format(i))

    with open(scen_dir + "set_nodesModel.dat", "w") as f:
        for i in nodesModel:
            f.write("{}\n".format(i))

    with open(scen_dir + "set_nodesModelSel.dat", "w") as f:
        for i in nodesModel:
            f.write("{}\n".format(i))

    with open(scen_dir + "set_years.dat", "w") as f:
        for i in years:
            f.write("{}\n".format(i))

    with open(scen_dir + "set_yearsSel.dat", "w") as f:
        for i in yearsToCalc:
            f.write("{}\n".format(i))

    # %%
    # converter parameters
    df_converter_units = merge_dfs(list_converter_units)
    df_converter_units.round(3).to_dat(scen_dir + "converter_capacityParam.dat")

    df_converter_tech = merge_dfs(list_converter_techs)
    df_converter_tech.round(3).to_dat(scen_dir + "converter_techParam.dat")

    df_converter_coefficient = merge_dfs(list_converter_coef)
    df_converter_coefficient.round(3).to_dat(scen_dir + "converter_coefficient.dat")

    df_converter_coefficient_profile = merge_dfs(list_converter_coef_profile)
    df_converter_coefficient_profile.round(4).to_dat(
        scen_dir + "converter_coefficientProfile.dat"
    )

    df_converter_activity_profile = merge_dfs(list_converter_activity_profile)
    df_converter_activity_profile.round(4).to_dat(
        scen_dir + "converter_activityProfile.dat"
    )

    # %%
    # source-sink parameters
    df_sourcesink_asum = merge_dfs(list_sourcesink_asum)
    df_sourcesink_asum.round(3).to_dat(scen_dir + "sourcesink_annualSum.dat")

    df_sourcesink_cfg = merge_dfs(list_sourcesink_cfg)
    df_sourcesink_cfg.round(3).to_dat(scen_dir + "sourcesink_config.dat")

    df_sourcesink_ts = concat_ts(list_sourcesink_ts)
    df_sourcesink_ts.round(3).to_dat(scen_dir + "sourcesink_timeSeries.dat")

    # %%
    # storage parameters
    df_storage_units = merge_dfs(list_storage_units)
    df_storage_units.round(3).to_dat(scen_dir + "storage_reservoirParam.dat")

    df_storage_techs = merge_dfs(list_storage_techs)
    df_storage_techs.round(3).to_dat(scen_dir + "storage_techParam.dat")

    df_storage_size = merge_dfs(list_storage_size)
    df_storage_size.round(3).to_dat(scen_dir + "storage_sizeParam.dat")

    # %%
    # transport parameters
    # # corridor parameters
    df_transport_distance = merge_dfs(list_transport_distance)
    df_transport_distance.round(3).to_dat(scen_dir + "transport_distanceParam.dat")

    df_link_map = merge_dfs(list_transport_linkStartEnd)
    df_link_map.round(3).to_dat(scen_dir + "transport_linkStartEnd.dat")

    links = sorted(list(set(df_link_map.index.get_level_values(0))))
    with open(scen_dir + "set_linksData.dat", "w") as f:
        for i in links:
            f.write("{}\n".format(i))

    # # network parameters
    df_transport_coefficient = merge_dfs(list_transport_coef)
    df_transport_coefficient.round(3).to_dat(scen_dir + "transport_coefficient.dat")

    df_transport_coefPerDist = merge_dfs(list_transport_coefPerDist)
    df_transport_coefPerDist.round(3).to_dat(scen_dir + "transport_coefPerDistance.dat")

    df_transport_coefPerFlow = merge_dfs(list_transport_coefPerFlow)
    df_transport_coefPerFlow.round(3).to_dat(scen_dir + "transport_coefPerFlow.dat")

    df_transport_gridsegment = merge_dfs(list_transport_gridseg)
    df_transport_gridsegment.round(3).to_dat(scen_dir + "transport_gridSegments.dat")

    df_transport_cap = merge_dfs(list_transport_lines)
    df_transport_cap.round(3).to_dat(scen_dir + "transport_linesParam.dat")

    df_transport_reactance = merge_dfs(list_transport_reactance)
    df_transport_reactance.round(3).to_dat(scen_dir + "transport_reactPerDistance.dat")

    df_transport_tech = merge_dfs(list_transport_techs)
    df_transport_tech.round(3).to_dat(scen_dir + "transport_techParam.dat")

    # %%
    # indicator parameters
    df_indicators_convunits = merge_dfs(list_indicators_perConv)
    df_indicators_convunits.round(3).to_dat(scen_dir + "accounting_converterUnits.dat")

    df_indicators_storunits = merge_dfs(list_indicators_perStor)
    df_indicators_storunits.round(3).to_dat(scen_dir + "accounting_storageUnits.dat")

    df_indicators_act = merge_dfs(list_indicators_perAct)
    df_indicators_act.round(3).to_dat(scen_dir + "accounting_converterActivity.dat")

    df_indicators_lines = merge_dfs(list_indicators_perLine)
    df_indicators_lines.round(3).to_dat(scen_dir + "accounting_transportLines.dat")

    df_indicators_distance = merge_dfs(list_indicators_perDistance)
    df_indicators_distance.round(3).to_dat(
        scen_dir + "accounting_transportDistance.dat"
    )

    df_indicators_sourcesink = merge_dfs(list_indicators_perSourceSink)
    df_indicators_sourcesink.round(3).to_dat(scen_dir + "accounting_sourcesinkFlow.dat")

    df_accounting_ind = merge_dfs(list_indicators_perIndicator)
    df_accounting_ind.round(3).to_dat(scen_dir + "accounting_perIndicator.dat")

    df_indicators_bounds = merge_dfs(list_indicators_bounds)
    df_indicators_bounds.round(3).to_dat(scen_dir + "accounting_indicatorBounds.dat")

    df_indicators_bounds_lines = merge_dfs(list_indicators_bounds_lines)
    df_indicators_bounds_lines.round(3).to_dat(
        scen_dir + "accounting_indicatorBoundsLines.dat"
    )

    df_indicators_convStartup = merge_dfs(list_indicators_convStartup)
    df_indicators_convStartup.round(3).to_dat(
        scen_dir + "accounting_converterStartup.dat"
    )

    # %%
    # sets derived from parameters
    converter_techs = []
    storage_techs = []
    transport_techs = []
    grid_segments = []
    sourcesink_techs = []
    commodities = []
    activities = []
    indicators = []

    if not df_converter_units.empty:
        converter_techs = sorted(
            list(set(df_converter_units.index.get_level_values(2)))
        )
    if not df_storage_units.empty:
        storage_techs = sorted(list(set(df_storage_units.index.get_level_values(2))))
    if not df_sourcesink_cfg.empty:
        sourcesink_techs = sorted(
            list(set(df_sourcesink_cfg.index.get_level_values(2)))
        )
    if not df_transport_tech.empty:
        transport_techs = sorted(list(set(df_transport_tech.index.get_level_values(0))))
    if not df_transport_gridsegment.empty:
        grid_segments = sorted(
            list(set(df_transport_gridsegment.index.get_level_values(0)))
        )
    if not df_converter_coefficient.empty:
        commodities = sorted(
            list(
                set(
                    commodities
                    + list(df_converter_coefficient.index.get_level_values(3))
                )
            )
        )
    if not df_indicators_sourcesink.empty:
        commodities = sorted(
            list(
                set(
                    commodities
                    + list(df_indicators_sourcesink.index.get_level_values(3))
                )
            )
        )
    if not df_converter_coefficient.empty:
        activities = sorted(
            list(set(df_converter_coefficient.index.get_level_values(2)))
        )
    if not df_indicators_act.empty:
        indicators = sorted(
            list(set(indicators + list(df_indicators_act.index.get_level_values(0))))
        )
    if not df_indicators_convunits.empty:
        indicators = sorted(
            list(
                set(
                    indicators + list(df_indicators_convunits.index.get_level_values(0))
                )
            )
        )
    if not df_indicators_sourcesink.empty:
        indicators = sorted(
            list(
                set(
                    indicators
                    + list(df_indicators_sourcesink.index.get_level_values(0))
                )
            )
        )
    if not df_indicators_bounds.empty:
        indicators = sorted(
            list(set(indicators + list(df_indicators_bounds.index.get_level_values(2))))
        )
    if not df_indicators_bounds_lines.empty:
        indicators = sorted(
            list(
                set(
                    indicators
                    + list(df_indicators_bounds_lines.index.get_level_values(2))
                )
            )
        )
    if not df_indicators_convStartup.empty:
        indicators = sorted(
            list(
                set(
                    indicators
                    + list(df_indicators_convStartup.index.get_level_values(0))
                )
            )
        )
    if not df_accounting_ind.empty:
        indicators = sorted(
            list(set(indicators + list(df_accounting_ind.index.get_level_values(0))))
        )
        indicators = sorted(
            list(set(indicators + list(df_accounting_ind.index.get_level_values(1))))
        )

    with open(scen_dir + "set_converter_techs.dat", "w") as f:
        for i in converter_techs:
            f.write("{}\n".format(i))

    with open(scen_dir + "set_storage_techs.dat", "w") as f:
        for i in storage_techs:
            f.write("{}\n".format(i))

    with open(scen_dir + "set_sourcesink_techs.dat", "w") as f:
        for i in sourcesink_techs:
            f.write("{}\n".format(i))

    with open(scen_dir + "set_transport_techs.dat", "w") as f:
        for i in transport_techs:
            f.write("{}\n".format(i))

    with open(scen_dir + "set_commodities.dat", "w") as f:
        for i in commodities:
            f.write("{}\n".format(i))

    with open(scen_dir + "set_indicators.dat", "w") as f:
        for i in indicators:
            f.write("{}\n".format(i))

    with open(scen_dir + "set_activities.dat", "w") as f:
        for i in activities:
            f.write("{}\n".format(i))

    with open(scen_dir + "set_gridsegments.dat", "w") as f:
        for i in grid_segments:
            f.write("{}\n".format(i))
