# %% [markdown]
# # Tutorial 3 - part a: setting up the model
#
# In this tutorial we have a closer look at **transport technologies**. In the second tutorial we had added technologies to store the electrical energy from the volatile renewable sources. As a next step, in this tutorial we include the possibility to transport energy between the model nodes.
# 
#
# As mentioned during tutorial_02, we will use it as a base model here by simply importing the REMixStructure object "m"
# filled from that tutorial and adding a transport technology to it.

# %%
# import dependencies
import os
import sys
import pathlib
import pandas as pd
import numpy as np

# import the function to write out all *.dat files
p = pathlib.Path("../").absolute()
sys.path.append(p.as_posix())

# load REMixStructure object "m" for the base model from tutorial_01a_build.py
p1 = pathlib.Path("../tutorial_02/").absolute()
sys.path.append(p1.as_posix())
from tutorial_02a_build import m

# loading paths to model directories from config.yaml (saved in base model)
model_dir = m.config["system"]["modelDirectory"]
data_dir = m.config["system"]["dataDirectory"]
result_dir = m.config["system"]["resultDirectory"]
# gams_dir = m.config["system"]["gamsDirectory"]
# os.environ["GAMS_DIR"] = gams_dir

# define often-used shortcut
idx = pd.IndexSlice
# %% [markdown]
# ## Adding a transport technology
#
# After loading the model and dependencies from our base model (i.e. tutorial_01.py), we can now simply add the
# components of the storage.
#
# Storage technologies are typically comprised of two parts:
# (1) the energy storage itself;
# (2) the component for charging and discharging the storage.
#
# Similarly, in REMix the storages are also built on top of two different components. A storage converter for charging
# and discharging a storage reservoir and that reservoir itself that contains the chosen commodity (in this case
# electricity).
#
# ### The charging/discharging unit (=converter)
#
# First, we will define the storage converter, i.e. the charging/discharging unit.
#
# We can use the same features we used for the converters of conventional power plants. The difference is that a storage
# by definition converts one commodity into the same commodity (e.g. electricity to electricity).
#
# As an example, we introduce a lithium-ion battery as electricity storage.
# %% 
# First we need to set up the link connections in the data by defining the starting and ending node of each link
link_names = ["DE__FR", "FR__CH", "DE__CH", "CH__IT"]
data_nodes = m.list_nodesData

link_connections = pd.DataFrame(index=pd.MultiIndex.from_product([link_names, data_nodes]))
link_connections.loc[idx["DE__FR","DE_data"], ["start"]] = 1
link_connections.loc[idx["DE__FR","FR_data"], ["end"]] = 1
link_connections.loc[idx["FR__CH","FR_data"], ["start"]] = 1
link_connections.loc[idx["FR__CH","CH_data"], ["end"]] = 1
link_connections.loc[idx["DE__CH","DE_data"], ["start"]] = 1
link_connections.loc[idx["DE__CH","CH_data"], ["end"]] = 1
link_connections.loc[idx["CH__IT","CH_data"], ["start"]] = 1
link_connections.loc[idx["CH__IT","IT_data"], ["end"]] = 1
link_connections = link_connections.dropna(how="all").fillna(0)

m.list_transport_linkStartEnd.append(link_connections)
link_connections

# %%
# Next we define the lengths for each corridor. Here we can use different terrain types.
terrains = ["land", "sea"]

link_lengths = pd.DataFrame(index=pd.MultiIndex.from_product([link_names, terrains]))
link_lengths.loc[idx["DE__FR","land"], ["distance"]] = 1006.3
link_lengths.loc[idx["FR__CH","land"], ["distance"]] = 660.1
link_lengths.loc[idx["DE__CH","land"], ["distance"]] = 528.8
link_lengths.loc[idx["CH__IT","land"], ["distance"]] = 630.0
link_lengths.loc[idx["DE__FR","sea"], ["distance"]] = 0.0
link_lengths.loc[idx["FR__CH","sea"], ["distance"]] = 0.0
link_lengths.loc[idx["DE__CH","sea"], ["distance"]] = 0.0
link_lengths.loc[idx["CH__IT","sea"], ["distance"]] = 0.0
#link_lengths = link_lengths.dropna()

m.list_transport_distanceParam.append(link_lengths)
link_lengths

# %%
# With the line corridors now defined, we can start adding lines to be optimized to the model.
years_to_calc = m.list_yearsToCalc
transport_techs = ["HVDC"]

link_caps = pd.DataFrame(index=pd.MultiIndex.from_product([link_names, years_to_calc, transport_techs]))
link_caps.loc[:, ["linesUpperLimit"]] = 100 # Allow to build 15 GW for all links as the upper limit
#link_caps = link_caps.fillna(0)

m.list_transport_linesParam.append(link_caps)
link_caps

# %%
# Define the technology information of the network
tech_params = pd.DataFrame(index=pd.MultiIndex.from_product([transport_techs, years_to_calc]))
tech_params["lifeTime"] = 40
tech_params.loc[:, "flowUpperLimit"] = 1

m.list_transport_techParam.append(tech_params)
tech_params

# %%
# Define the commodity and rated capacity of the network technology
commodity = ['Elec']

transport_coefficient = pd.DataFrame(index=pd.MultiIndex.from_product([transport_techs, years_to_calc, commodity]))
transport_coefficient["coefficient"] = 1 # GWh / h 

m.list_transport_coefficient.append(transport_coefficient)
transport_coefficient

# %%
# Define the losses for the converter stations
coef_per_flow = pd.DataFrame(index=pd.MultiIndex.from_product([transport_techs, years_to_calc, commodity]))
coef_per_flow["coefPerFlow"] = -0.014 # electrical losses of 14 MWh / h for each flow of 1 GWh / h 

m.list_transport_coefPerFlow.append(coef_per_flow)
coef_per_flow

# %%
# Define the losses for the lines per km
coef_per_dist = pd.DataFrame(index=pd.MultiIndex.from_product([transport_techs, years_to_calc, commodity, terrains]))
coef_per_dist.loc[idx[:,:,:,"land"], idx["coefPerDistance"]] = -0.00004 # electrical losses of 40 kWh / h for each flow of 1 GWh / h and 1 km line length ~ 24 MWh / h for 600 km distance
coef_per_dist.loc[idx[:,:,:,"sea"], idx["coefPerDistance"]] = -0.00003

m.list_transport_coefPerDistance.append(coef_per_dist)
coef_per_dist

# %%
# Define indicators for each line built (for HVDC this is an AC/DC converter station at the beginning and end of the line)
cost_indicators = ["Invest", "OMFix"]
area = ['global']

link_indicators = pd.DataFrame(index=pd.MultiIndex.from_product([cost_indicators, area, transport_techs, years_to_calc]))
link_indicators.loc[idx["Invest", 'global'], "perLineBuild"] = 180
link_indicators.loc[idx["Invest", 'global'], "interest"] = 0.06
link_indicators.loc[idx["Invest", 'global'], "amorTime"] = 40
link_indicators.loc[idx["Invest", 'global'], "useAnnuity"] = 1
link_indicators.loc[idx["OMFix", 'global'], "perLineTotal"] = 1.8
link_indicators = link_indicators.fillna(0)

m.list_accounting_transportLines.append(link_indicators)
link_indicators

# %%
# Define indicators for each line-km built (this needs the additional set for terrain modifiers, such as land and sea)
indicators_distance = pd.DataFrame(index=pd.MultiIndex.from_product([cost_indicators, area, transport_techs, years_to_calc, terrains]))
indicators_distance.loc[idx["Invest",'global',:,:,"land"], "perDistanceBuild"] = 0.544 
indicators_distance.loc[idx["Invest",'global',:,:,"land"], "interest"] = 0.06
indicators_distance.loc[idx["Invest",'global',:,:,"land"], "amorTime"] = 40
indicators_distance.loc[idx["Invest",'global',:,:,"land"], "useAnnuity"] = 1
indicators_distance.loc[idx["OMFix",'global',:,:,"land"], "perDistanceTotal"] = 0.00544 

indicators_distance.loc[idx["Invest",'global',:,:,"sea"], "perDistanceBuild"] = 0.975
indicators_distance.loc[idx["Invest",'global',:,:,"sea"], "interest"] = 0.06
indicators_distance.loc[idx["Invest",'global',:,:,"sea"], "amorTime"] = 40
indicators_distance.loc[idx["Invest",'global',:,:,"sea"], "useAnnuity"] = 1
indicators_distance.loc[idx["OMFix",'global',:,:,"sea"], "perDistanceTotal"] = 0.00975
indicators_distance = indicators_distance.fillna(0)

m.list_accounting_transportDistance.append(indicators_distance)
indicators_distance

# %%
# Add demand for Italy, France and Switzerland, therfore the HVDC-grid won't be useless.

timeseries = pd.read_csv('../_input/timeseries.csv', index_col=0)
demand_IT_FR_CH = timeseries[['demand_IT', 'demand_FR', 'demand_CH']]

demand_IT_FR_CH = demand_IT_FR_CH.div(1e3).mul(-1)
# transpose DataFrame for needed format
demand_IT_FR_CH = demand_IT_FR_CH.T

demand_IT_FR_CH = demand_IT_FR_CH.rename(index={'demand_IT': "IT_data", 'demand_FR': "FR_data", 'demand_CH': "CH_data"})
# %%
# add columns and set them as index
demand_IT_FR_CH["years"] = 2030
demand_IT_FR_CH["techs"] = "Demand"
demand_IT_FR_CH["commodity"] = "Elec"
demand_IT_FR_CH["type"] = "fixed"
demand_IT_FR_CH = demand_IT_FR_CH.set_index(["years", "techs", "commodity", "type"], append=True)

m.list_sourcesink_timeSeries.append(demand_IT_FR_CH)
demand_IT_FR_CH
m.list_sourcesink_timeSeries

# %%
# "sourcesink_config.dat" (demand configuration)
demand_cfg = pd.DataFrame(
    index=pd.MultiIndex.from_product([["IT_data", 'FR_data', 'CH_data'], m.list_yearsToCalc, ["Demand"], ["Elec"]])
)
demand_cfg["usesFixedProfile"] = 1

m.list_sourcesink_config.append(demand_cfg)
demand_cfg
# %%
# Add converter capacities to the data nodes of France, Switzerland and Italy.
converter_capacityParam = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.list_nodesData, m.list_yearsToCalc, ["CCGT", "PV", "Wind_onshore"]]
    )
)
converter_capacityParam.loc[idx[("FR_data", "CH_data", "IT_data"), :, "CCGT"], "unitsUpperLimit"] = 100  # GW_el
converter_capacityParam.loc[idx[("FR_data", "CH_data", "IT_data"), :, "CCGT"], "unitsLowerLimit"] = 0  # GW_el

m.list_converter_capacityParam.append(converter_capacityParam)
converter_capacityParam


# %%
# "sourcesink_annualSum.dat"
# limiting the annual sum of fuel imports into a model region
sourcesink_annualSum = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.list_nodesData, m.list_yearsToCalc, ["FuelImport"], ["CH4"]]
    )
)
sourcesink_annualSum.loc[idx[("FR_data", "CH_data", "IT_data"), :, :, :], "upper"] = np.inf
sourcesink_annualSum.dropna(inplace=True)

m.list_sourcesink_annualSum.append(sourcesink_annualSum)
sourcesink_annualSum
# %%
# "sourcesink_config.dat" (import configuration)
sourcesink_config = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.list_nodesData, m.list_yearsToCalc, ["FuelImport"], ["CH4"]]
    )
)
sourcesink_config.loc[idx[("FR_data", "CH_data", "IT_data"), :, :, :], "usesUpperSum"] = 1
sourcesink_config.loc[idx[("FR_data", "CH_data", "IT_data"), :, :, :], "usesLowerProfile"] = 1
sourcesink_config.dropna(inplace=True)

m.list_sourcesink_config.append(sourcesink_config)
sourcesink_config


# %%
# "sourcesink_annualSum.dat"
# limiting annual sum of carbon emissions
sourcesink_annualSum = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.list_nodesData, m.list_yearsToCalc, ["Emission"], ["CO2"]]
    )
)
sourcesink_annualSum.loc[idx[("FR_data", "CH_data", "IT_data"), :, :, :], "lower"] = -np.inf
sourcesink_annualSum.dropna(inplace=True)

m.list_sourcesink_annualSum.append(sourcesink_annualSum)
sourcesink_annualSum
# %%
# "sourcesink_config.dat" (emission configuration)
sourcesink_config = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.list_nodesData, m.list_yearsToCalc, ["Emission"], ["CO2"]]
    )
)
sourcesink_config.loc[idx[("FR_data", "CH_data", "IT_data"), :, :, :], "usesLowerSum"] = 1
sourcesink_config.loc[idx[("FR_data", "CH_data", "IT_data"), :, :, :], "usesUpperProfile"] = 1
sourcesink_config.dropna(inplace=True)

m.list_sourcesink_config.append(sourcesink_config)
sourcesink_config