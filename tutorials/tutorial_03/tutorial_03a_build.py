# %% [markdown]
# # Tutorial 3 - part a: setting up the model
#
# In this tutorial we have a closer look at **transport technologies**. In the second tutorial we had added
# technologies to store the electrical energy from the volatile renewable sources. As a next step, in this tutorial we
# include the possibility to transport energy between the model nodes.
#
#
# As done before, we will use the previous tutorial_02 as a base model by simply importing the filled REMixInstance
# `m` from that tutorial and adding a transport technology to it.

# %%
# import dependencies
import sys
import pathlib
import pandas as pd
import numpy as np

# import the function to write out all *.dat files
p = pathlib.Path("../").absolute()
sys.path.append(p.as_posix())

# load REMixInstance `m` for the base model from `tutorial_02a_build.py`
p1 = pathlib.Path("../tutorial_02/").absolute()
sys.path.append(p1.as_posix())
from tutorial_02a_build import m

# loading paths to model directories from `config_tutorials.yaml` (saved in base model)
model_dir = m.config["system"]["modelDirectory"]
data_dir = m.config["system"]["dataDirectory"]
result_dir = m.config["system"]["resultDirectory"]

# define often-used shortcut
idx = pd.IndexSlice
# %% [markdown]
# ## Adding a transport technology
#
# After loading the model and dependencies from our base model, we can now simply add the components of the transport
# technology. In this tutorial, this will be a high-voltage direct current ("HVDC") grid.

# %% [markdown]
# First we need to set up the link connections in the data by defining the starting and ending node of each link
# %%
# transport_linkStartEnd.dat
link_names = ["DE__FR", "FR__CH", "DE__CH", "CH__IT"]
data_nodes = m.set.nodesdata

link_connections = pd.DataFrame(
    index=pd.MultiIndex.from_product([link_names, data_nodes])
)
link_connections.loc[idx["DE__FR", "DE_data"], ["start"]] = 1
link_connections.loc[idx["DE__FR", "FR_data"], ["end"]] = 1
link_connections.loc[idx["FR__CH", "FR_data"], ["start"]] = 1
link_connections.loc[idx["FR__CH", "CH_data"], ["end"]] = 1
link_connections.loc[idx["DE__CH", "DE_data"], ["start"]] = 1
link_connections.loc[idx["DE__CH", "CH_data"], ["end"]] = 1
link_connections.loc[idx["CH__IT", "CH_data"], ["start"]] = 1
link_connections.loc[idx["CH__IT", "IT_data"], ["end"]] = 1
link_connections = link_connections.dropna(how="all").fillna(0)

m.parameter.transport_linkstartend.append(link_connections)
link_connections
# %% [markdown]
# Next we define the lengths for each corridor. Here we can use different terrain types.
# %%
# transport_distanceParam.dat
terrains = ["land", "sea"]

link_lengths = pd.DataFrame(index=pd.MultiIndex.from_product([link_names, terrains]))
link_lengths.loc[idx["DE__FR", "land"], ["distance"]] = 1006.3
link_lengths.loc[idx["FR__CH", "land"], ["distance"]] = 660.1
link_lengths.loc[idx["DE__CH", "land"], ["distance"]] = 528.8
link_lengths.loc[idx["CH__IT", "land"], ["distance"]] = 630.0
link_lengths.loc[idx["DE__FR", "sea"], ["distance"]] = 0.0
link_lengths.loc[idx["FR__CH", "sea"], ["distance"]] = 0.0
link_lengths.loc[idx["DE__CH", "sea"], ["distance"]] = 0.0
link_lengths.loc[idx["CH__IT", "sea"], ["distance"]] = 0.0
# link_lengths = link_lengths.dropna()

m.parameter.transport_distanceparam.append(link_lengths)
link_lengths
# %% [markdown]
# With the line corridors now defined, we can start adding lines to be optimized to the model.
# %%
# "parameter.transport_linesparam.dat"
transport_techs = ["HVDC"]

link_caps = pd.DataFrame(
    index=pd.MultiIndex.from_product([link_names, m.set.yearssel, transport_techs])
)
link_caps.loc[
    :, ["linesUpperLimit"]
] = 100  # Allow to build 15 GW for all links as the upper limit

m.parameter.transport_linesparam.append(link_caps)
link_caps
# %% [markdown]
# Define the technology information of the network
# %%
# "transport_techParam.dat"
tech_params = pd.DataFrame(
    index=pd.MultiIndex.from_product([transport_techs, m.set.yearssel])
)
tech_params["lifeTime"] = 40
tech_params.loc[:, "flowUpperLimit"] = 1

m.parameter.transport_techparam.append(tech_params)
tech_params
# %% [markdown]
# Define the commodity and rated capacity of the network technology
# %%
# "transport_coefficient.dat"
commodity = ["Elec"]

transport_coefficient = pd.DataFrame(
    index=pd.MultiIndex.from_product([transport_techs, m.set.yearssel, commodity])
)
transport_coefficient["coefficient"] = 1  # GWh / h

m.parameter.transport_coefficient.append(transport_coefficient)
transport_coefficient
# %% [markdown]
# Define the losses for the converter stations
# %%
# "transport_coefPerFlow.dat"
coef_per_flow = pd.DataFrame(
    index=pd.MultiIndex.from_product([transport_techs, m.set.yearssel, commodity])
)
coef_per_flow[
    "coefPerFlow"
] = -0.014  # electrical losses of 14 MWh/h for each flow of 1 GWh/h

m.parameter.transport_coefperflow.append(coef_per_flow)
coef_per_flow

# %% [markdown]
# Define the losses for the lines per km
# %%
# "transport_coefPerDistance.dat"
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

m.parameter.transport_coefperflow.append(coef_per_dist)
coef_per_dist
# %% [markdown]
# Define indicators for each line built
# (for HVDC this is an AC/DC converter station at the beginning and end of the line)
# %%
# "accounting_transportLines.dat"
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

m.parameter.accounting_transportlines.append(link_indicators)
link_indicators
# %% [markdown]
# Define indicators for each line-km built (this needs the additional set for terrain modifiers, such as land and sea)
# %%
# "accounting_transportDistance.dat"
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

m.parameter.accounting_transportdistance.append(indicators_distance)
indicators_distance
# %% [markdown]
# ## Adding additional demand and converters to the model
# Add profiles for PV and Wind onshore in for data nodes of France, Switzerland and Italy.
# %%
# "converter_activityProfile.dat"
profiles = pd.read_csv("../_input/profiles.csv", index_col=0)

for data_node in ["CH_data", "FR_data", "IT_data"]:

    converter_activityProfile = profiles[["PV", "Wind_onshore"]]

    # convert from MW to GW
    converter_activityProfile = converter_activityProfile.div(1e3).T

    converter_activityProfile = converter_activityProfile.div(
        converter_activityProfile.max(axis=1), axis=0
    )
    converter_activityProfile.index.names = ["techs"]

    converter_activityProfile["region"] = data_node
    converter_activityProfile["years"] = 2030
    converter_activityProfile["type"] = "upper"
    converter_activityProfile = converter_activityProfile.reset_index().set_index(
        ["region", "years", "techs", "type"]
    )

    m.profile.converter_activityprofile.append(converter_activityProfile)

m.profile.converter_activityprofile
converter_activityProfile
# %% [markdown]
# Add demand data nodes of France, Switzerland and Italy.
# %%
# "sourcesink_profile.dat"
demand_IT_FR_CH = profiles[["demand_IT", "demand_FR", "demand_CH"]]

demand_IT_FR_CH = demand_IT_FR_CH.div(1e3).mul(-1)
# transpose DataFrame for needed format
demand_IT_FR_CH = demand_IT_FR_CH.T

demand_IT_FR_CH = demand_IT_FR_CH.rename(
    index={"demand_IT": "IT_data", "demand_FR": "FR_data", "demand_CH": "CH_data"}
)

# add columns and set them as index
demand_IT_FR_CH["years"] = 2030
demand_IT_FR_CH["techs"] = "Demand"
demand_IT_FR_CH["commodity"] = "Elec"
demand_IT_FR_CH["type"] = "fixed"
demand_IT_FR_CH = demand_IT_FR_CH.set_index(
    ["years", "techs", "commodity", "type"], append=True
)

m.profile.sourcesink_profile.append(demand_IT_FR_CH)
demand_IT_FR_CH
# %%
# "sourcesink_config.dat" (demand configuration)
demand_cfg = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["IT_data", "FR_data", "CH_data"], m.set.yearssel, ["Demand"], ["Elec"]]
    )
)
demand_cfg["usesFixedProfile"] = 1

m.parameter.sourcesink_config.append(demand_cfg)
demand_cfg
# %% [markdown]
# Add converter capacities to the data nodes of France, Switzerland and Italy.
# %%
# "converter_capacityParam.dat"
converter_capacityParam = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.set.nodesdata, m.set.yearssel, ["CCGT", "PV", "Wind_onshore"]]
    )
)
converter_capacityParam.loc[
    idx[("FR_data", "CH_data", "IT_data"), :, "CCGT"], "unitsUpperLimit"
] = 50  # GW_el
converter_capacityParam.loc[
    idx[("FR_data", "CH_data", "IT_data"), :, "CCGT"], "unitsLowerLimit"
] = 0  # GW_el
converter_capacityParam.loc[
    idx[("FR_data", "CH_data", "IT_data"), :, "Wind_onshore"], "unitsUpperLimit"
] = 100  # GW_el
converter_capacityParam.loc[
    idx[("FR_data", "CH_data", "IT_data"), :, "Wind_onshore"], "unitsLowerLimit"
] = 0  # GW_el
converter_capacityParam.loc[
    idx[("FR_data", "CH_data", "IT_data"), :, "PV"], "unitsUpperLimit"
] = 100  # GW_el
converter_capacityParam.loc[
    idx[("FR_data", "CH_data", "IT_data"), :, "PV"], "unitsLowerLimit"
] = 0  # GW_el

converter_capacityParam = converter_capacityParam.dropna(how="all")

m.parameter.converter_capacityparam.append(converter_capacityParam)
converter_capacityParam
# %%
# limiting the annual sum of fuel imports into a model region
# "sourcesink_annualSum.dat"
sourcesink_annualSum = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.set.nodesdata, m.set.yearssel, ["FuelImport"], ["CH4"]]
    )
)
sourcesink_annualSum.loc[
    idx[("FR_data", "CH_data", "IT_data"), :, :, :], "upper"
] = np.inf
sourcesink_annualSum.dropna(inplace=True)

m.parameter.sourcesink_annualsum.append(sourcesink_annualSum)
sourcesink_annualSum

# %%
# limiting annual sum of carbon emissions
sourcesink_annualSum = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.set.nodesdata, m.set.yearssel, ["Emission"], ["CO2"]]
    )
)
sourcesink_annualSum.loc[
    idx[("FR_data", "CH_data", "IT_data"), :, :, :], "lower"
] = -np.inf
sourcesink_annualSum.dropna(inplace=True)

m.parameter.sourcesink_annualsum.append(sourcesink_annualSum)
sourcesink_annualSum
# %%
# "sourcesink_config.dat" (emission configuration)
sourcesink_config = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.set.nodesdata, m.set.yearssel, ["Emission"], ["CO2"]]
    )
)
sourcesink_config.loc[
    idx[("FR_data", "CH_data", "IT_data"), :, :, :], "usesLowerSum"
] = 1
sourcesink_config.loc[
    idx[("FR_data", "CH_data", "IT_data"), :, :, :], "usesUpperProfile"
] = 1
sourcesink_config.dropna(inplace=True)

m.parameter.sourcesink_config.append(sourcesink_config)
sourcesink_config

# %%
sourcesink_config = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.set.nodesdata, m.set.yearssel, ["FuelImport"], ["CH4"]]
    )
)
sourcesink_config.loc[
    idx[("FR_data", "CH_data", "IT_data"), :, :, :], "usesUpperSum"
] = 1
sourcesink_config.loc[
    idx[("FR_data", "CH_data", "IT_data"), :, :, :], "usesLowerProfile"
] = 1
sourcesink_config.dropna(inplace=True)

m.parameter.sourcesink_config.append(sourcesink_config)
sourcesink_config
