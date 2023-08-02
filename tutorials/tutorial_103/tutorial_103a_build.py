# %% [markdown]
# (tutorial_103_label)=
#
# # Tutorial 103 - Inter-regional energy transportation
#
# The image below shows the overview of different regions, that will be modeled
# in this tutorial.
# The individual regions are modeled identically to the previous tutrial, but
# they are connected with transport lines.
#
# <div style="text-align: center;">
#
# ![Model regions overview for tutorial 103](../../img/REMix_tutorial103.svg "Model regions overview for tutorial 103")
#
# Model regions overview for tutorial 103
#
# </div>
#
# <div style="text-align: center;">
#
# ![Per region model for tutorial 103](../../img/REMix_tutorial102.svg "Per region model for tutorial 103")
#
# Per region model for tutorial 103
#
# </div>
#
# ## Part a: setting up the model
#
# In this tutorial we have a closer look at **transport technologies**.
# In the second tutorial we had added technologies to store the electrical
# energy from the volatile renewable sources.
# As a next step, in this tutorial we include the possibility to transport
# energy between the model nodes.
#
# As done before, we will use the previous tutorial_102 as a base model by
# reading its files into an Instance object `m` and adding a transport
# technology to it.

# %%
# import dependencies
from remix.framework.api.instance import Instance
import pandas as pd
import numpy as np
import pathlib as pt

# reading previous tutorial into Instance object `m`
_path_tut102_data = pt.Path("../tutorial_102/data")

if not _path_tut102_data.exists():
    raise IOError("You need to run tutorial 102a first!")

m = Instance.from_path(_path_tut102_data)

# setting the directory the model data should be written to
# a folder "./data" in the project directory is the default in REMix
m.datadir = "./data"

# define often-used shortcut
idx = pd.IndexSlice
# %% [markdown]
# ### Adding a transport technology
#
# After loading the model and dependencies from our base model, we can now
# simply add the components of the transport technology.
# In this tutorial, this will be a high-voltage direct current ("HVDC") grid.

# %% [markdown]
# First we need to set up the link connections in the data by defining the
# starting and ending node of each link
# %%
# "transport_linkStartEnd"
link_names = ["R1__R2", "R2__R3", "R1__R3", "R3__R4"]
data_nodes = m.set.nodesdata

link_connections = pd.DataFrame(
    index=pd.MultiIndex.from_product([link_names, data_nodes])
)
link_connections.loc[idx["R1__R2", "R1_data"], ["start"]] = 1
link_connections.loc[idx["R1__R2", "R2_data"], ["end"]] = 1
link_connections.loc[idx["R2__R3", "R2_data"], ["start"]] = 1
link_connections.loc[idx["R2__R3", "R3_data"], ["end"]] = 1
link_connections.loc[idx["R1__R3", "R1_data"], ["start"]] = 1
link_connections.loc[idx["R1__R3", "R3_data"], ["end"]] = 1
link_connections.loc[idx["R3__R4", "R3_data"], ["start"]] = 1
link_connections.loc[idx["R3__R4", "R4_data"], ["end"]] = 1
link_connections = link_connections.dropna(how="all").fillna(0)

m.parameter.add(link_connections, "transport_linkstartend")
link_connections
# %% [markdown]
# Next we define the lengths for each corridor.
# We can use different distance types.
# %%
# "transport_distanceParam"
terrains = ["land", "sea"]

link_lengths = pd.DataFrame(index=pd.MultiIndex.from_product([link_names, terrains]))
link_lengths.loc[idx["R1__R2", "land"], ["distance"]] = 1006.3
link_lengths.loc[idx["R2__R3", "land"], ["distance"]] = 660.1
link_lengths.loc[idx["R1__R3", "land"], ["distance"]] = 528.8
link_lengths.loc[idx["R3__R4", "land"], ["distance"]] = 630.0
link_lengths.loc[idx["R1__R2", "sea"], ["distance"]] = 0.0
link_lengths.loc[idx["R2__R3", "sea"], ["distance"]] = 0.0
link_lengths.loc[idx["R1__R3", "sea"], ["distance"]] = 0.0
link_lengths.loc[idx["R3__R4", "sea"], ["distance"]] = 0.0
# link_lengths = link_lengths.dropna()

m.parameter.add(link_lengths, "transport_distanceparam")
# %% [markdown]
# With the line corridors now defined, we can start adding lines to be optimized
# to the model.
# %%
# "transport_linesParam"
transport_techs = ["HVDC"]

link_caps = pd.DataFrame(
    index=pd.MultiIndex.from_product([link_names, m.set.yearssel, transport_techs])
)
link_caps.loc[
    :, ["linesUpperLimit"]
] = 100  # Allow to build 100 GW for all links as the upper limit

m.parameter.add(link_caps, "transport_linesparam")
link_caps
# %% [markdown]
# Define the technology information of the network
# %%
# "transport_techParam"
tech_params = pd.DataFrame(
    index=pd.MultiIndex.from_product([transport_techs, m.set.yearssel])
)
tech_params.loc[:, "lifeTime"] = 40
tech_params.loc[:, "flowUpperLimit"] = 1

m.parameter.add(tech_params, "transport_techparam")
tech_params
# %% [markdown]
# Define the commodity and rated capacity of the network technology
# %%
# "transport_coefficient"
commodity = ["Elec"]

transport_coefficient = pd.DataFrame(
    index=pd.MultiIndex.from_product([transport_techs, m.set.yearssel, commodity])
)
transport_coefficient["coefficient"] = 1  # GWh / h

m.parameter.add(transport_coefficient, "transport_coefficient")
transport_coefficient
# %% [markdown]
# Define the losses for the converter stations
# %%
# "transport_coefPerFlow"
coef_per_flow = pd.DataFrame(
    index=pd.MultiIndex.from_product([transport_techs, m.set.yearssel, commodity])
)
coef_per_flow[
    "coefPerFlow"
] = -0.014  # electrical losses of 14 MWh/h for each flow of 1 GWh/h

m.parameter.add(coef_per_flow, "transport_coefperflow")
coef_per_flow

# %% [markdown]
# Define the losses for the lines per km
# %%
# "transport_coefPerDistance"
coef_per_dist = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [transport_techs, m.set.yearssel, commodity, terrains]
    )
)
coef_per_dist.loc[
    idx[:, :, :, "land"], idx["coefPerDistance"]
] = (
    -0.00004
)  # electrical losses of 40 kWh / h for each flow of 1 GWh / h and 1 km line length ~ 24 MWh / h for 600 km distance
coef_per_dist.loc[idx[:, :, :, "sea"], idx["coefPerDistance"]] = -0.00003

m.parameter.add(coef_per_dist, "transport_coefperdistance")
coef_per_dist
# %% [markdown]
# Define indicators for each line built
# (for HVDC this is an AC/DC converter station at the beginning and end of the
# line)
# %%
# "accounting_transportLines"
cost_indicators = ["Invest", "OMFix"]
area = ["global"]

link_indicators = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [cost_indicators, area, transport_techs, m.set.yearssel]
    )
)
link_indicators.loc[idx["Invest", "global"], "perLineBuild"] = 180
link_indicators.loc[idx["Invest", "global"], "interest"] = 0.06
link_indicators.loc[idx["Invest", "global"], "amorTime"] = 40
link_indicators.loc[idx["Invest", "global"], "useAnnuity"] = 1
link_indicators.loc[idx["OMFix", "global"], "perLineTotal"] = 1.8
link_indicators = link_indicators.fillna(0)

m.parameter.add(link_indicators, "accounting_transportlines")
link_indicators
# %% [markdown]
# Define indicators for each line-km built (this needs the additional set for
# distance-type modifiers, such as land and sea)
# %%
# "accounting_transportDistance"
indicators_distance = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [cost_indicators, area, transport_techs, m.set.yearssel, terrains]
    )
)
indicators_distance.loc[
    idx["Invest", "global", :, :, "land"], "perDistanceBuild"
] = 0.544
indicators_distance.loc[idx["Invest", "global", :, :, "land"], "interest"] = 0.06
indicators_distance.loc[idx["Invest", "global", :, :, "land"], "amorTime"] = 40
indicators_distance.loc[idx["Invest", "global", :, :, "land"], "useAnnuity"] = 1
indicators_distance.loc[
    idx["OMFix", "global", :, :, "land"], "perDistanceTotal"
] = 0.00544

indicators_distance.loc[
    idx["Invest", "global", :, :, "sea"], "perDistanceBuild"
] = 0.975
indicators_distance.loc[idx["Invest", "global", :, :, "sea"], "interest"] = 0.06
indicators_distance.loc[idx["Invest", "global", :, :, "sea"], "amorTime"] = 40
indicators_distance.loc[idx["Invest", "global", :, :, "sea"], "useAnnuity"] = 1
indicators_distance.loc[
    idx["OMFix", "global", :, :, "sea"], "perDistanceTotal"
] = 0.00975
indicators_distance = indicators_distance.fillna(0)

m.parameter.add(indicators_distance, "accounting_transportdistance")
indicators_distance
# %% [markdown]
# ### Adding additional demand and converters to the model
#
# Add profiles for PV and Wind onshore in for data nodes of R2, R3 and R4.
# %%
# "converter_activityProfile"
profiles = pd.read_csv("../_input/profiles.csv", index_col=0)

for data_node in ["R3_data", "R2_data", "R4_data"]:

    converter_activityProfile = profiles[["PV", "WindOnshore"]]

    # convert from MW to GW
    converter_activityProfile = converter_activityProfile.div(1e3).T

    converter_activityProfile = converter_activityProfile.div(
        converter_activityProfile.max(axis=1), axis=0
    )
    converter_activityProfile.index.names = ["techs"]

    converter_activityProfile["region"] = data_node
    converter_activityProfile["years"] = "2030"
    converter_activityProfile["type"] = "upper"
    converter_activityProfile = converter_activityProfile.reset_index().set_index(
        ["region", "years", "techs", "type"]
    )

    m.profile.add(converter_activityProfile, "converter_activityprofile")

m.profile.converter_activityprofile
converter_activityProfile.iloc[:, 0:8]
# %% [markdown]
# Add demand data nodes of R2, R3 and R4.
# %%
# "sourcesink_profile"
demand_R4_R2_CH = profiles[["demand_R4", "demand_R2", "demand_R3"]]

demand_R4_R2_CH = demand_R4_R2_CH.div(1e3).mul(-1)
# transpose DataFrame for needed format
demand_R4_R2_CH = demand_R4_R2_CH.T

demand_R4_R2_CH = demand_R4_R2_CH.rename(
    index={"demand_R4": "R4_data", "demand_R2": "R2_data", "demand_R3": "R3_data"}
)

# add columns and set them as index
demand_R4_R2_CH["years"] = "2030"
demand_R4_R2_CH["techs"] = "Demand"
demand_R4_R2_CH["commodity"] = "Elec"
demand_R4_R2_CH["type"] = "fixed"
demand_R4_R2_CH = demand_R4_R2_CH.set_index(
    ["years", "techs", "commodity", "type"], append=True
)

m.profile.add(demand_R4_R2_CH, "sourcesink_profile")
demand_R4_R2_CH.iloc[:, 0:8]
# %%
# "sourcesink_config" (demand configuration)
demand_cfg = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["R4_data", "R2_data", "R3_data"], m.set.yearssel, ["Demand"], ["Elec"]]
    )
)
demand_cfg["usesFixedProfile"] = 1

m.parameter.add(demand_cfg, "sourcesink_config")
demand_cfg
# %% [markdown]
# Add converter capacities to the data nodes of R2, R3 and R4.
# %%
# "converter_capacityParam"
converter_capacityParam = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.set.nodesdata, m.set.yearssel, ["CCGT", "PV", "WindOnshore"]]
    )
)
converter_capacityParam.loc[
    idx[("R2_data", "R3_data", "R4_data"), :, "CCGT"], "unitsUpperLimit"
] = 50  # GW_el
converter_capacityParam.loc[
    idx[("R2_data", "R3_data", "R4_data"), :, "CCGT"], "unitsLowerLimit"
] = 0  # GW_el
converter_capacityParam.loc[
    idx[("R2_data", "R3_data", "R4_data"), :, "WindOnshore"], "unitsUpperLimit"
] = 100  # GW_el
converter_capacityParam.loc[
    idx[("R2_data", "R3_data", "R4_data"), :, "WindOnshore"], "unitsLowerLimit"
] = 0  # GW_el
converter_capacityParam.loc[
    idx[("R2_data", "R3_data", "R4_data"), :, "PV"], "unitsUpperLimit"
] = 100  # GW_el
converter_capacityParam.loc[
    idx[("R2_data", "R3_data", "R4_data"), :, "PV"], "unitsLowerLimit"
] = 0  # GW_el

converter_capacityParam = converter_capacityParam.dropna(how="all")

m.parameter.add(converter_capacityParam, "converter_capacityparam")
converter_capacityParam
# %%
# limiting the annual sum of fuel imports into a model region
# "sourcesink_annualSum"
sourcesink_annualSum = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.set.nodesdata, m.set.yearssel, ["FuelImport"], ["CH4"]]
    )
)
sourcesink_annualSum.loc[
    idx[("R2_data", "R3_data", "R4_data"), :, :, :], "upper"
] = np.inf
sourcesink_annualSum.dropna(inplace=True)

m.parameter.add(sourcesink_annualSum, "sourcesink_annualsum")
sourcesink_annualSum

# %%
# limiting annual sum of carbon emissions
sourcesink_annualSum = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.set.nodesdata, m.set.yearssel, ["Emission"], ["CO2"]]
    )
)
sourcesink_annualSum.loc[
    idx[("R2_data", "R3_data", "R4_data"), :, :, :], "lower"
] = -np.inf
sourcesink_annualSum.dropna(inplace=True)

m.parameter.add(sourcesink_annualSum, "sourcesink_annualsum")
sourcesink_annualSum
# %%
# "sourcesink_config" (emission configuration)
sourcesink_config = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.set.nodesdata, m.set.yearssel, ["Emission"], ["CO2"]]
    )
)
sourcesink_config.loc[
    idx[("R2_data", "R3_data", "R4_data"), :, :, :], "usesLowerSum"
] = 1
sourcesink_config.loc[
    idx[("R2_data", "R3_data", "R4_data"), :, :, :], "usesUpperProfile"
] = 1
sourcesink_config.dropna(inplace=True)

m.parameter.add(sourcesink_config, "sourcesink_config")
sourcesink_config

# %%
sourcesink_config = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.set.nodesdata, m.set.yearssel, ["FuelImport"], ["CH4"]]
    )
)
sourcesink_config.loc[
    idx[("R2_data", "R3_data", "R4_data"), :, :, :], "usesUpperSum"
] = 1
sourcesink_config.loc[
    idx[("R2_data", "R3_data", "R4_data"), :, :, :], "usesLowerProfile"
] = 1
sourcesink_config.dropna(inplace=True)

m.parameter.add(sourcesink_config, "sourcesink_config")
sourcesink_config
# %%
# writing files to `data/` directory
m.write(fileformat="dat")
# %% [markdown]
# That's it. We have successfully added transport links to our model.
# We can now start a GAMS optimization run (part b).
