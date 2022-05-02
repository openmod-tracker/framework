# %% [markdown]
# # Tutorial 1 - Part a: setting up the model
#
# This is the first tutorial to introduce a way to set up a model in REMix. It presents a basic model with four regions
# including renewable energy sources, a conventional power plant technologies, an electrical demand and accounting for
# carbon emissions.
#
# For the general structure of REMix tutorials have a look at the README.
#
# We will build a first base model to be used i later tutorials to build up on and include other energy system
# components (like energy storage and transportation) as well as technologies (e.g. electric vehicles) and concepts
# (e.g. demand response, resilience).

# %% [markdown]
# ## Setting up Python
#
# In this first section, we are importing the Python packages needed to run the model and later exemplary evaluation.
# There are also directories defined where the model data and optimization results will later be stored.
#
# For the purpose of the tutorials, we have prepared some dummy data with time profiles that will also be loaded here.

# %%
# importing dependencies
import os
import sys
import pathlib
import pandas as pd
import numpy as np
import yaml
# %% [markdown]
# ## Installation of REMix tools
#
# There are some dedicated functions written for the REMix modeling framework.
# These need to be installed in your Python environment for the following
# imports to work.
# %%
# import the function to write out all *.dat files
p = pathlib.Path("../").absolute()
sys.path.append(p.as_posix())

from REMixClasses import REMixStructure  # FIXME: maybe package one day and include in remixtools (misotools)

# define often-used shortcut
idx = pd.IndexSlice
# %% [markdown]
# ## General introduction to building models in REMix
#
# For the setup of a model in REMix, preprocessing of data is necessary. To do that, the tutorials make use of Pandas
# DataFrames. These are separately set up and collected in lists, before these are being written to *.dat files that
# are used as input to the solver.
#
# For the creation of Pandas (pd) DataFrames, we will typically use the pd.DataFrame class. In addition, we use the
# pd.MultiIndex.from_product method to generate a multi-index (e.g. here 3 index layers with the first describing the
# indicator, the second describing the indicator used to derive the first indicator and third the years).
#
# In the following section, the lists to collect the Pandas DataFrames in are initialised in the REMixStructure object
# "m" (as in "model"). This object is a container in which we will collect all necessary model data.
#
# Not all of the lists initialised with the REMixStructure object "m" will be filled in this first tutorial. This is
# especially true for storage technologies and energy transportation. These two concepts (and more) will be introduced
# in later tutorials.
#
# One more note: if you do not provide a feature (i.e. fill an empty list), REMix will run anyway without that feature
# but with the other available files/features.
#
# If you are not yet familiar with the basic functions of Pandas, you can check out the 10-minute tutorial in the
# Pandas documentation: https://pandas.pydata.org/pandas-docs/stable/user_guide/10min.html

# %%
# initialize model structure of REMix
m = REMixStructure()
# %%
# load model configuration
with open("../config_tutorials.yaml", "r") as file:
    m.config = yaml.load(file, Loader=yaml.Loader)

# loading paths to model directories from config_tutorials.yaml
model_dir = m.config["system"]["modelDirectory"]
data_dir = m.config["system"]["dataDirectory"]
result_dir = m.config["system"]["resultDirectory"]
gams_dir = m.config["system"]["gamsDirectory"]
os.environ["GAMS_DIR"] = gams_dir

# load input data
df_timeseries = pd.read_csv("../_input/timeseries.csv", index_col=0)
# %% [markdown]
# ## Defining the model scope
#
# Here is where the model building starts. First of all, we define the model scope.
#
# The model scope describes the fundamental dimensions of the model, e.g. which distinct regions and years are modeled.
#
# ### Spatial scope
#
# - nodesData : describes the regions for which input data is provided such as time series and capacities for power
# plants
# - nodesModel : describes the model regions which can be the same as the data regions if the optimization should be
# done in full resolution. However, they can also be aggregated regions such as BeNeLux for aggregating Belgium,
# Netherlands and Luxembourg.
# - df_nodesAggr : describes the aggregation mapping for data to model regions. This can be a 1:1 mapping (like
# "CH_data" to "CH_model") or a n:1 mapping (like e.g. "DE_North_data" and "DE_South_data" to "DE_model") if multiple
# data regions should be summed up to a model region.
#
# ### Temporal scope
#
# - years : the individual years which can be modeled for historical and new power plants
# - yearsToCalc : the years which should be optimized during the run. For now we only use a single year to be optimized.
#
# Our model will comprise four regions, also referred to as "nodes", whose names can be arbitrarily chosen. Here, they
# are called "CH_model", "DE_model", "FR_model" and "IT_model". They have nothing to do with the actual energy systems
# of the countries these abbreviations hint at, however.

# %%
# DataFrame for aggregation from data to model regions
m.df_nodesAggr = pd.DataFrame(
    [
        ["CH_data", "CH_model", 1],
        ["DE_data", "DE_model", 1],
        ["FR_data", "FR_model", 1],
        ["IT_data", "IT_model", 1],
    ]
)
m.df_nodesAggr.columns = ["nodesData", "nodesModel", "aggregate"]
m.df_nodesAggr.set_index(["nodesData", "nodesModel"], inplace=True)
m.df_nodesAggr["aggregate"] = ""
m.df_nodesAggr.columns = [""]

# Get the data and model regions based on the mapping
m.nodesData = list(sorted(set(m.df_nodesAggr.index.get_level_values(0))))
m.nodesModel = list(sorted(set(m.df_nodesAggr.index.get_level_values(1))))

# Set the years to be considered in the model and the years to be optimized
m.years = [1980, 1990, 2000, 2010, 2020, 2030, 2040, 2050]
m.yearsToCalc = [2030]
# %% [markdown]
# ## Setting the objective function and indicator bounds
#
# Models in REMix are usually optimized based on a cost-minimization approach. The framework theoretically also allows
# other approaches.
#
# We will use four different types of commodities - electricity, methane, carbon dioxide and system costs. We will use
# the following units for those commodities:
#
# - Elec : electricity in GWh_el
# - CH4 : methane in GWh_ch
# - CO2 : carbon dioxide emissions in tsd. t or kt
# - Cost (Invest, OMVar, OMFix, CarbonCost, FuelCost) : cost values in million EUR or MEUR
#
# In the first DataFrame we define a value for the indicator "SystemCost" and column "obj" to -1 to communicate that we
# want to minimize this indicator. Similarly, a value of 1 would indicate a maximization. The first field is used for
# the regional and year dimensions. The value "global" uses all the regions in the system (in this example CH_model,
# DE_model, FR_model, IT_model), whereas the value "horizon" takes into account all years in the set "yearsToCalc"
# (here only 2030).
#
# We set a social discount rate in the same DataFrame, which will be the default value throughout the model, but can be
# overwritten for certain technologies or model regions if wanted.

# %%
# "accounting_indicatorBounds.dat"
# setting the objective function and indicator bounds
df_indicators_obj = pd.DataFrame(
    index=pd.MultiIndex.from_product([["global"], ["horizon"], ["SystemCost"]])
)
df_indicators_obj["obj"] = -1  # minimization of system costs
df_indicators_obj["discount"] = 0.07  # social discount rate for the indicators

m.list_indicators_bounds.append(df_indicators_obj)
df_indicators_obj
# %% [markdown]
# We are also setting up the indicators we want to account for as "SystemCost" in the model.
#
# Indicators are used for general accounting inside the energy system. For this purpose we introduce an indicator
# "SystemCost" to reflect the overall costs of the system. This indicator is calculated by summing up the following
# individual cost indicators with an equal weighting of 1 in the df_accounting_ind(icators) DataFrame.
#
# - "Invest" : investment cost for a technology unit (in MEUR/MW)
# - "OMVar" : variable operation and maintenance cost  (in MEUR/MWh) (not set in this tutorial)
# - "OMFix" . fix operation and maintenance costs (in MEUR/MW/year)
# - "FuelCost" : costs for imports of methane into the model regions (in MEUR/MWh)

# %%
# "accounting_perIndicator.dat"
# set up accounting per indicator for all years to calculate
df_accounting_ind = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [
            ["SystemCost"],
            [
                "Invest",
                "OMFix",
                "FuelCost",
            ],
            ["global"],
            m.yearsToCalc,  # we want the accounting to happen for all years we run the optimization for
        ]
    )
)
df_accounting_ind["perIndicator"] = 1

m.list_indicators_perIndicator.append(df_accounting_ind)
df_accounting_ind
# %% [markdown]
# ## Converter technologies
#
# ### Adding converter technologies
#
# In this section, the basic structure of including different converter technologies in REMix is introduced.
#
# In this basic model, we introduce the possibility for the model to build methane-fired combined-cycle gas turbines
# (CCGT), solar power plants (PV) and onshore wind turbine (Wind_onshore). The names chosen for the technologies are
# completely arbitrary.

# %%
# "converter_techParam.dat"
# setting technology parameters
df_converter_tech = pd.DataFrame(
    index=pd.MultiIndex.from_product([["CCGT", "PV", "Wind_onshore"], m.yearsToCalc])
)
df_converter_tech.loc[idx["CCGT"], "lifeTime"] = 30  # years
df_converter_tech.loc[
    idx["CCGT"], "activityUpperLimit"
] = 1  # availability of technology

df_converter_tech.loc[idx["PV"], "lifeTime"] = 20  # years
df_converter_tech.loc[
    idx["PV"], "activityUpperLimit"
] = 0  # this value will be replaced later on with the normalized feed-in time series

df_converter_tech.loc[idx["Wind_onshore"], "lifeTime"] = 25
df_converter_tech.loc[
    idx["Wind_onshore"], "activityUpperLimit"
] = 0  # this value will be replaced later on with the normalized feed-in time series

m.list_converter_techs.append(df_converter_tech)
df_converter_tech
# %%
# "converter_capacityParam.dat"
# defining upper and/or lower limits for converter technologies
df_converter_units = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["DE_data"], m.yearsToCalc, ["CCGT", "PV", "Wind_onshore"]]
    )
)
df_converter_units.loc[idx[:, :, "CCGT"], "unitsUpperLimit"] = 100  # GW_el
df_converter_units.loc[idx[:, :, "CCGT"], "unitsLowerLimit"] = 0  # GW_el
df_converter_units.loc[idx[:, :, "PV"], "unitsUpperLimit"] = 40  # GW_el
df_converter_units.loc[idx[:, :, "PV"], "unitsLowerLimit"] = 0  # GW_el
df_converter_units.loc[idx[:, :, "Wind_onshore"], "unitsUpperLimit"] = 60  # GW_el
df_converter_units.loc[idx[:, :, "Wind_onshore"], "unitsLowerLimit"] = 0  # GW_el

m.list_converter_units.append(df_converter_units)
df_converter_units
# %% [markdown]
# Activities in REMix are the conversion processes a technology can perform. For this example we define an activity
# "Powergen" (as in power generation).
#
# For the CCGT technology this means burning methane in order to get electricity and carbon dioxide as a by-product of
# the combustion process.
#
# For the renewable energy sources wind and PV we model the activity "Powergen" as generating electricity with an
# efficiency of 1, because sun and wind are theoretically infinitely available, so no "fuel" is actually lost in the
# conversion process. The actual potential for wind and solar energy is also modeled, but later on (as "activities",
# see below).

# %%
# "converter_coefficient.dat"
df_converter_coef = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [
            ["CCGT", "PV", "Wind_onshore"],
            m.yearsToCalc,
            ["Powergen"],
            ["CH4", "Elec", "CO2"],
        ]
    )
)

df_converter_coef.loc[idx["CCGT", :, :, "Elec"], "coefficient"] = 1  # GWh_el
df_converter_coef.loc[idx["CCGT", :, :, "CH4"], "coefficient"] = -1.587  # GWh_ch
df_converter_coef.loc[idx["CCGT", :, :, "CO2"], "coefficient"] = 0.320  # kt CO2

df_converter_coef.loc[idx["PV", :, :, "Elec"], "coefficient"] = 1  # GWh_el

df_converter_coef.loc[idx["Wind_onshore", :, :, "Elec"], "coefficient"] = 1  # GWh_el

df_converter_coef.dropna(how="all", inplace=True)
m.list_converter_coef.append(df_converter_coef)
df_converter_coef
# %% [markdown]
# Since we now introduced a conversion unit that runs on variable renewable energy, we need to limit the profile for
# the activity on the potential feed-in. We can do this in a similar way to adding the electrical demand profile.
#
# The values in the timeseries.csv are given in mega watt (MW) of electrical feed-in. We need to normalize them to
# values between 0 and 1. This normalized profile describes the maximum activity per unit of power plant.
#
# Example: 10 PV units with 1 GW rated capacity each (as specified by the activity parameter) with an activity profile
# of 0.24 in hour 11 could produce up to 10 * 1 GWh/h * 0.24 = 2.4 GWh/h.

# %%
# "converter_activityProfile.dat"
# load the timeseries DataFrame, select its PV and Wind_onshore columns
df_converter_act_profiles = df_timeseries[["PV", "Wind_onshore"]]

# convert from MW to GW
df_converter_act_profiles = df_converter_act_profiles.div(1e3).T

df_converter_act_profiles = df_converter_act_profiles.div(
    df_converter_act_profiles.max(axis=1), axis=0
)
df_converter_act_profiles.index.names = ["techs"]

# add columns and set them as index
df_converter_act_profiles["region"] = "DE_data"
df_converter_act_profiles["years"] = 2030
df_converter_act_profiles["type"] = "upper"
df_converter_act_profiles = df_converter_act_profiles.reset_index().set_index(
    ["region", "years", "techs", "type"]
)

m.list_converter_activity_profile.append(df_converter_act_profiles)
df_converter_act_profiles
# %%
# "accounting_converterUnits.dat"
# setting the costs of technologies
df_indicators_units = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["Invest", "OMFix"], ["global"], ["CCGT", "PV", "Wind_onshore"], m.yearsToCalc]
    )
).sort_index()

df_indicators_units.loc[
    idx["Invest", "global", "CCGT", 2030], "perUnitBuild"
] = 700.0  # Mio EUR per unit
df_indicators_units.loc[
    idx["Invest", "global", "CCGT", 2030], "useAnnuity"
] = 1  # binary yes/no
df_indicators_units.loc[idx["Invest", "global", "CCGT", 2030], "amorTime"] = 30  # years
df_indicators_units.loc[
    idx["Invest", "global", "CCGT", 2030], "interest"
] = 0.06  # percent
df_indicators_units.loc[
    idx["OMFix", "global", "CCGT", 2030], "perUnitTotal"
] = 28.0  # Mio EUR per unit

df_indicators_units.loc[idx["Invest", "global", "PV", 2030], "perUnitBuild"] = 518.0
df_indicators_units.loc[idx["Invest", "global", "PV", 2030], "useAnnuity"] = 1
df_indicators_units.loc[idx["Invest", "global", "PV", 2030], "amorTime"] = 20
df_indicators_units.loc[idx["Invest", "global", "PV", 2030], "interest"] = 0.06
df_indicators_units.loc[idx["OMFix", "global", "PV", 2030], "perUnitTotal"] = 7.7

df_indicators_units.loc[
    idx["Invest", "global", "Wind_onshore", 2030], "perUnitBuild"
] = 1368.0
df_indicators_units.loc[idx["Invest", "global", "Wind_onshore", 2030], "useAnnuity"] = 1
df_indicators_units.loc[idx["Invest", "global", "Wind_onshore", 2030], "amorTime"] = 25
df_indicators_units.loc[
    idx["Invest", "global", "Wind_onshore", 2030], "interest"
] = 0.025
df_indicators_units.loc[
    idx["OMFix", "global", "Wind_onshore", 2030], "perUnitTotal"
] = 25.8

df_indicators_units.fillna(0, inplace=True)
m.list_indicators_perConv.append(df_indicators_units)
df_indicators_units
# %% [markdown]
# ## Sources and sinks
#
# ### Adding a demand time series as sink
#
# In this part, we set a demand for the data node "DE_data" (which is aggregated to the model node "DE_model") only.
# The region name and year have to be included in the `df_nodesAggr` and `years` defined in the beginning. The name for
# the source-sink technology (here: "Demand") can be freely chosen.
#
# We need to specify that the demand is applied to the electrical commodity and that this timeseries needs to be
# matched exactly on an hour-by-hour level.

# %%
# "sourcesink_timeSeries.dat"
# load the timeseries DataFrame, select the demand column
df_demand_ts = df_timeseries[["demand"]]

# divide by 1000 to convert to GW, multiply with -1 because this is the
# REMix convention for accounting for sinks/demand
df_demand_ts = df_demand_ts.div(1e3).mul(-1)
# transpose DataFrame for needed format
df_demand_ts = df_demand_ts.T

# add columns and set them as index
df_demand_ts["region"] = "DE_data"
df_demand_ts["years"] = 2030
df_demand_ts["techs"] = "Demand"
df_demand_ts["commodity"] = "Elec"
df_demand_ts["type"] = "fixed"
df_demand_ts = df_demand_ts.set_index(["region", "years", "techs", "commodity", "type"])

m.list_sourcesink_ts.append(df_demand_ts)
df_demand_ts
# %% [markdown]
# Now that we have created the time series, we need to create a config with the information that the created timeseries
# should go into the model as fixed profiles.

# %%
# "sourcesink_config.dat" (demand configuration)
df_demand_cfg = pd.DataFrame(
    index=pd.MultiIndex.from_product([["DE_data"], m.yearsToCalc, ["Demand"], ["Elec"]])
)
df_demand_cfg["usesFixedProfile"] = 1

m.list_sourcesink_cfg.append(df_demand_cfg)
df_demand_cfg
# %% [markdown]
# ### Add sources for fuels and sinks for carbon emissions
#
# Since CCGT uses CH4 as a fuel, we need to allow import of CH4 for the model region DE_model (since the technology is
# only installed there). This is very similar to the source-sink technology we used for the electrical demand. However,
# in this case we want to be able to import an unlimited amount of fuel at a fixed price of 0.0306 million EU/ GWh_ch.
# By adding a lower profile of 0, we ensure the model cannot export fuel to make money.

# %%
# "sourcesink_annualSum.dat"
# limiting the annual sum of fuel imports into a model region
df_fuel_avail_asum = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["DE_data"], m.yearsToCalc, ["FuelImport"], ["CH4"]]
    )
)
df_fuel_avail_asum["upper"] = np.inf

m.list_sourcesink_asum.append(df_fuel_avail_asum)
df_fuel_avail_asum
# %%
# "sourcesink_config.dat" (import configuration)
df_fuel_avail_cfg = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["DE_data"], m.yearsToCalc, ["FuelImport"], ["CH4"]]
    )
)
df_fuel_avail_cfg["usesUpperSum"] = 1
df_fuel_avail_cfg["usesLowerProfile"] = 1

m.list_sourcesink_cfg.append(df_fuel_avail_cfg)
df_fuel_avail_cfg
# %%
# "accounting_sourcesinkFlow.dat"
# setting a cost for methane imports
df_fuel_cost = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["FuelCost"], ["global"], m.yearsToCalc, ["FuelImport"], ["CH4"]]
    )
)
df_fuel_cost["perFlow"] = 0.03060  # Mio EUR per GWh_ch CH4

m.list_indicators_perSourceSink.append(df_fuel_cost)
df_fuel_cost
# %% [markdown]
# Similar to the fuel source we need to specify a sink for our carbon emissions. In this case we need to use negative
# values since the carbon is leaving our frame of accounting. So we specify a lower sum of -infinity and an upper
# profile of 0 (meaning we are not allowed to extract carbon out of the atmosphere). By changing the condition from
# -infinity to -100, we could also impose a carbon limit of 100 kilotonnes of CO2. Or we could add a new indicator
# "CarbonCost" (at the top) which accounts for the carbon flow out of the system and imposes an associated cost.

# %%
# "sourcesink_annualSum.dat"
# limiting annual sum of carbon emissions
df_carbon_emission_asum = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["DE_data"], m.yearsToCalc, ["Emission"], ["CO2"]]
    )
)
df_carbon_emission_asum["lower"] = -np.inf

m.list_sourcesink_asum.append(df_carbon_emission_asum)
df_carbon_emission_asum
# %%
# "sourcesink_config.dat" (emission configuration)
df_carbon_emission_cfg = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["DE_data"], m.yearsToCalc, ["Emission"], ["CO2"]]
    )
)
df_carbon_emission_cfg["usesLowerSum"] = 1
df_carbon_emission_cfg["usesUpperProfile"] = 1

m.list_sourcesink_cfg.append(df_carbon_emission_cfg)
df_carbon_emission_cfg
# %% [markdown]
# We have finished building our REMix data model now. In part b of this tutorial_01, we are looking into how we can
# execute it.
