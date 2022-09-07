# %% [markdown]
# # Tutorial 1 - part a: setting up the model
#
# This is the first tutorial to introduce a way to set up a model in REMix. It presents a basic model with four regions
# including renewable energy sources, conventional power plant technologies, an electrical demand and accounting for
# carbon emissions.
#
# For the general structure of REMix tutorials have a look at the README.
#
# We will build a first base model to be used in later tutorials to build up on and include other energy system
# components (like energy storage and transportation) as well as technologies (e.g. electric vehicles) and concepts
# (e.g. demand response).
#
# DISCLAIMER: The way we are importing the REMixStructure object `m` in this and the following tutorials is prone to
# cause problems. It works in this special case, but we are and want to make aware that this is not best practice.

# %% [markdown]
# ## Setting up Python
#
# In this first section, we are importing the Python packages needed to run the model and later exemplary evaluation.
# There are also directories defined where the model data and optimization results will later be stored.
#
# For the purpose of the tutorials, we have prepared some dummy data with time profiles that will also be loaded here.

# %%
# importing dependencies
import numpy as np
import pandas as pd
import yaml

from remix.framework.metadata.schemas import default_dataframes
from remix.framework.api.dataset import ScenarioData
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
# In the following section, the lists to collect the Pandas DataFrames in are initialized in the REMixStructure object
# `m` (as in "model"). This object is a container in which we will collect all necessary model data.
#
# Not all of the lists initialised with the REMixStructure object `m` will be filled in this first tutorial. This is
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
idx = pd.IndexSlice
model = default_dataframes("latest")
sets = model["sets"]
params = model["parameters"]
profiles = model["timeseries"]
maps = model["maps"]
# %% [markdown]
# In our REMix tutorials, we are working with a config file (`config_tutorials.yaml`). This might seem exaggerated at
# first sight, but allows for an easy extension of the model afterwards. For now, it is sufficient to adapt the GAMS
# path according your system configuration for the tutorials to be successfully executed.
# %%
# load model configuration
with open("../config_tutorials.yaml", "r") as file:
    config = yaml.load(file, Loader=yaml.Loader)

# loading paths to model directories from config_tutorials.yaml
model_dir = config["system"]["modelDirectory"]
data_dir = config["system"]["dataDirectory"]
result_dir = config["system"]["resultDirectory"]

# load input data
raw_profiles = pd.read_csv("../_input/profiles.csv", index_col=0)
# %% [markdown]
# ## Defining the model scope
#
# Here is where the model building starts. First of all, we define the model scope.
#
# The model scope describes the fundamental dimensions of the model, e.g. which distinct regions and years are modeled.
#
# ### Spatial scope
#
# - `list_nodesData` : describes the regions for which input data is provided such as profiles and capacities for
# power plants
# - `list_nodesModel` : describes the model regions which can be the same as the data regions if the optimization
# should be done in full resolution. However, they can also be aggregated regions such as BeNeLux for aggregating
# Belgium, Netherlands and Luxembourg.
# - `list_nodesAggr` : describes the aggregation mapping for data to model regions. This can be a 1:1 mapping (like
# `CH_data` to `CH_model`) or a n:1 mapping (like e.g. "DE_North_data" and "DE_South_data" to `DE_model`) if multiple
# data regions should be summed up to a model region.
#
# ### Temporal scope
#
# - `list_years` : the individual years which can be modeled for historical and new power plants
# - `list_yearsToCalc` : the years which should be optimized during the run. For now we only use a single year to be
# optimized.
#
# Our model will comprise four regions, also referred to as "nodes", whose names can be arbitrarily chosen. Here, they
# are called `CH_model`, `DE_model`, `FR_model` and `IT_model`. However, they have nothing to do with the actual energy
# systems of the countries these abbreviations hint at.

# %%
# "map_aggregateNodesModel.dat"
# DataFrame for aggregation from data to model regions
maps["map_aggregatenodesmodel"] = pd.DataFrame({"":4 * [""] }, index=pd.MultiIndex.from_tuples(
    [
        ("CH_data", "CH_model"),
        ("DE_data", "DE_model"),
        ("FR_data", "FR_model"),
        ("IT_data", "IT_model"),
    ]
),
)
# Get the data and model regions based on the mapping
# "set_nodesData.dat"
sets["set_nodesdata"] = list(sorted(set(maps["map_aggregatenodesmodel"].index.get_level_values(0))))
# "set_nodesModel" & "set_nodesModelSel"
sets["set_nodesmodel"] = list(sorted(set(maps["map_aggregatenodesmodel"].index.get_level_values(1))))
sets["set_nodesmodelsel"] = list(sorted(set(maps["map_aggregatenodesmodel"].index.get_level_values(1))))
sets["set_years"]  = ["1980", "1990", "2000", "2010", "2020", "2030", "2040", "2050"]
sets["set_yearssel"]  = ["2030"]
# %% [markdown]
# ## Setting the objective function and indicator bounds
#
# Models in REMix are usually optimized based on a cost-minimization approach. The framework theoretically also allows
# other approaches.
#
# We will use different types of commodities - electricity, methane, carbon dioxide - and system costs as indicator. We
# will use the following units for these:
#
# - Elec : electricity in GWh_el
# - CH4 : methane in GWh_ch
# - CO2 : carbon dioxide emissions in tsd. t or kt
# - Cost (Invest, OMVar, OMFix, CarbonCost, FuelCost) : cost values in million EUR or MEUR
#
# In the first DataFrame we define a value for the indicator `SystemCost` and column `obj` to -1 to communicate that we
# want to minimize this indicator. Similarly, a value of 1 would indicate a maximization. The first field is used for
# the regional and year dimensions. The value `global` uses all the regions in the system (in this example CH_model,
# DE_model, FR_model, IT_model), whereas the value `horizon` takes into account all years in the set `list_yearsToCalc`
# (here only 2030).
#
# We set a social discount rate in the same DataFrame, which will be the default value throughout the model, but can be
# overwritten for certain technologies or model regions if wanted.

# %%
# "accounting_indicatorBounds.dat"
# setting the objective function and indicator bounds
sets["set_indicators"].extend(["SystemCost"])
acc_indBounds = pd.DataFrame(
    index=pd.MultiIndex.from_product([["global"], ["horizon"], ["SystemCost"]])
)
acc_indBounds["obj"] = -1  # minimization of system costs
acc_indBounds["discount"] = 0.07  # social discount rate for the indicators

params["accounting_indicatorbounds"] = pd.concat([params["accounting_indicatorbounds"], acc_indBounds])
params["accounting_indicatorbounds"] 
# %% [markdown]
# We are also setting up the indicators we want to account for as `SystemCost` in the model.
#
# Indicators are used for general accounting inside the energy system. For this purpose we introduce an indicator
# `SystemCost` to reflect the overall costs of the system. This indicator is calculated by summing up the following
# individual cost indicators with an equal weighting of 1 in the `accounting_perIndicator` DataFrame.
#
# - `Invest` : investment cost for a technology unit (in MEUR/MW)
# - `OMVar` : variable operation and maintenance cost  (in MEUR/MWh) (not set in this tutorial)
# - `OMFix` : fix operation and maintenance costs (in MEUR/MW/year)
# - `FuelCost` : costs for imports of methane into the model regions (in MEUR/MWh)

# %%
# "accounting_perIndicator.dat"
# set up accounting per indicator for all years to calculate
sets["set_indicators"].extend(["Invest", "OMFix", "FuelCost"])
acc_perIndicator = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [
            ["SystemCost"],
            [
                "Invest",
                "OMFix",
                "FuelCost",
            ],
            ["global"],
            sets["set_yearssel"],  # we want the accounting to happen for all years we run the optimization for
        ]
    )
)
acc_perIndicator["perIndicator"] = 1

params["accounting_perindicator"] = pd.concat([params["accounting_perindicator"], acc_perIndicator])
params["accounting_perindicator"]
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
sets["set_converter_techs"].extend(["CCGT", "PV", "Wind_onshore"])
converter_techParam = pd.DataFrame(
    index=pd.MultiIndex.from_product([sets["set_converter_techs"], sets["set_yearssel"]])
)
converter_techParam.loc[idx["CCGT"], "lifeTime"] = 30  # years
converter_techParam.loc[
    idx["CCGT"], "activityUpperLimit"
] = 1  # availability of technology

converter_techParam.loc[idx["PV"], "lifeTime"] = 20  # years
converter_techParam.loc[
    idx["PV"], "activityUpperLimit"
] = 0  # this value will be replaced later on with the normalized feed-in profile

converter_techParam.loc[idx["Wind_onshore"], "lifeTime"] = 25
converter_techParam.loc[
    idx["Wind_onshore"], "activityUpperLimit"
] = 0  # this value will be replaced later on with the normalized feed-in profile

params["converter_techparam"] = pd.concat([params["converter_techparam"], converter_techParam])
params["converter_techparam"] 
# %%
# "converter_capacityParam.dat"
# defining upper and/or lower limits for converter technologies
converter_capacityParam = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [sets["set_nodesdata"], sets["set_yearssel"], sets["set_converter_techs"]]
    )
)
converter_capacityParam.loc[idx["DE_data", :, "CCGT"], "unitsUpperLimit"] = 100  # GW_el
converter_capacityParam.loc[idx["DE_data", :, "CCGT"], "unitsLowerLimit"] = 0  # GW_el
converter_capacityParam.loc[idx["DE_data", :, "PV"], "unitsUpperLimit"] = 40  # GW_el
converter_capacityParam.loc[idx["DE_data", :, "PV"], "unitsLowerLimit"] = 0  # GW_el
converter_capacityParam.loc[idx["DE_data", :, "Wind_onshore"], "unitsUpperLimit"] = 60  # GW_el
converter_capacityParam.loc[idx["DE_data", :, "Wind_onshore"], "unitsLowerLimit"] = 0  # GW_el
converter_capacityParam.dropna(how="all", inplace=True)

params["converter_capacityparam"]  = pd.concat([params["converter_capacityparam"] , converter_capacityParam])
params["converter_capacityparam"] 
# %% [markdown]
# Activities in REMix are the conversion processes a technology can perform. For this example we define an activity
# "Powergen" (as in power generation).
#
# For the CCGT technology this means burning methane in order to get electricity and carbon dioxide as a by-product of
# the combustion process.
#
# For the renewable energy sources wind and PV we model the activity `Powergen` as generating electricity with an
# efficiency of 1, because sun and wind are theoretically infinitely available, so no "fuel" is actually lost in the
# conversion process. The actual potential for wind and solar energy is also modeled, but later on (as "activities",
# see below).

# %%
# "converter_coefficient.dat"
sets["set_activities"].extend(["Powergen"])
sets["set_commodities"].extend(["CH4", "Elec", "CO2"])
converter_coefficient = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [
            sets["set_converter_techs"],
            sets["set_yearssel"],
            ["Powergen"],
            ["CH4", "Elec", "CO2"],
        ]
    )
)
converter_coefficient.loc[idx["CCGT", :, :, "Elec"], "coefficient"] = 1  # GWh_el
converter_coefficient.loc[idx["CCGT", :, :, "CH4"], "coefficient"] = -1.587  # GWh_ch
converter_coefficient.loc[idx["CCGT", :, :, "CO2"], "coefficient"] = 0.320  # kt CO2

converter_coefficient.loc[idx["PV", :, :, "Elec"], "coefficient"] = 1  # GWh_el

converter_coefficient.loc[idx["Wind_onshore", :, :, "Elec"], "coefficient"] = 1  # GWh_el
converter_coefficient.dropna(how="all", inplace=True)

params["converter_coefficient"]  = pd.concat([params["converter_coefficient"] , converter_coefficient])
params["converter_coefficient"]
# %% [markdown]
# Since we now introduced a conversion unit that runs on variable renewable energy, we need to limit the profile for
# the activity on the potential feed-in. We can do this in a similar way to adding the electrical demand profile.
#
# The values in the `profiles.csv` are given in mega watt (MW) of electrical feed-in. We need to normalize them to
# values between 0 and 1. This normalized profile describes the maximum activity per unit of power plant.
#
# Example: 10 PV units with 1 GW rated capacity each (as specified by the activity parameter) with an activity profile
# of 0.24 in hour 11 could produce up to 10 * 1 GWh/h * 0.24 = 2.4 GWh/h.

# %%
# "converter_activityProfile.dat"
# load the profiles DataFrame, select its PV and Wind_onshore columns
converter_activityProfile = raw_profiles[["PV", "Wind_onshore"]]

converter_activityProfile = converter_activityProfile.div(1e3).T

converter_activityProfile = converter_activityProfile.div(
    converter_activityProfile.max(axis=1), axis=0
)
converter_activityProfile.index.names = ["techs"]

converter_activityProfile["region"] = "DE_data"
converter_activityProfile["years"] = "2030"
converter_activityProfile["type"] = "upper"
converter_activityProfile = converter_activityProfile.reset_index().set_index(
    ["region", "years", "techs", "type"]
)

profiles["converter_activityprofile"]  = pd.concat([profiles["converter_activityprofile"] , converter_activityProfile])
profiles["converter_activityprofile"] 
# %%
# "accounting_converterUnits.dat"
# setting the costs of technologies
accounting_converterUnits = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["Invest", "OMFix"], ["global"], ["CCGT", "PV", "Wind_onshore"], sets["set_yearssel"]]
    )
).sort_index()

accounting_converterUnits.loc[
    idx["Invest", "global", "CCGT", "2030"], "perUnitBuild"
] = 700.0  # Mio EUR per unit
accounting_converterUnits.loc[
    idx["Invest", "global", "CCGT", "2030"], "useAnnuity"
] = 1  # binary yes/no
accounting_converterUnits.loc[idx["Invest", "global", "CCGT", "2030"], "amorTime"] = 30  # years
accounting_converterUnits.loc[
    idx["Invest", "global", "CCGT", "2030"], "interest"
] = 0.06  # percent/100
accounting_converterUnits.loc[
    idx["OMFix", "global", "CCGT", "2030"], "perUnitTotal"
] = 28.0  # Mio EUR per unit

accounting_converterUnits.loc[idx["Invest", "global", "PV", "2030"], "perUnitBuild"] = 518.0
accounting_converterUnits.loc[idx["Invest", "global", "PV", "2030"], "useAnnuity"] = 1
accounting_converterUnits.loc[idx["Invest", "global", "PV", "2030"], "amorTime"] = 20
accounting_converterUnits.loc[idx["Invest", "global", "PV", "2030"], "interest"] = 0.06
accounting_converterUnits.loc[idx["OMFix", "global", "PV", "2030"], "perUnitTotal"] = 7.7

accounting_converterUnits.loc[
    idx["Invest", "global", "Wind_onshore", "2030"], "perUnitBuild"
] = 1368.0
accounting_converterUnits.loc[idx["Invest", "global", "Wind_onshore", "2030"], "useAnnuity"] = 1
accounting_converterUnits.loc[idx["Invest", "global", "Wind_onshore", "2030"], "amorTime"] = 25
accounting_converterUnits.loc[
    idx["Invest", "global", "Wind_onshore", "2030"], "interest"
] = 0.025
accounting_converterUnits.loc[
    idx["OMFix", "global", "Wind_onshore", "2030"], "perUnitTotal"
] = 25.8
accounting_converterUnits.fillna(0, inplace=True)

params["accounting_converterunits"]  = pd.concat([params["accounting_converterunits"] , accounting_converterUnits])
params["accounting_converterunits"] 
# %% [markdown]
# ## Sources and sinks
#
# ### Adding a demand profile as sink
#
# In this part, we set a demand for the data node `DE_data` (which is aggregated to the model node `DE_model`) only.
# The region name and year have to be included in the `list_nodesAggr` and `list_years` defined in the beginning. The
# name for the source-sink technology (here: `Demand`) can be freely chosen.
#
# We need to specify that the demand is applied to the electrical commodity and that this profile needs to be
# matched exactly on an hour-by-hour level.

# %%
# "sourcesink_profile.dat"
# load the profiles DataFrame, select the demand column
sourcesink_profile = raw_profiles[["demand"]]

# divide by 1000 to convert to GW, multiply with -1 because this is the
# REMix convention for accounting for sinks/demand
sourcesink_profile = sourcesink_profile.div(1e3).mul(-1)
# transpose DataFrame for needed format
sets["set_sourcesink_techs"].extend(["Demand"])
sourcesink_profile = raw_profiles[["demand"]]

sourcesink_profile = sourcesink_profile.div(1e3).mul(-1)

sourcesink_profile = sourcesink_profile.T

sourcesink_profile["nodesData"] = "DE_data"
sourcesink_profile["years"] = "2030"
sourcesink_profile["techs"] = "Demand"
sourcesink_profile["commodity"] = "Elec"
sourcesink_profile["type"] = "fixed"
sourcesink_profile = sourcesink_profile.set_index(["nodesData", "years", "techs", "commodity", "type"])

profiles["sourcesink_profile"]  = pd.concat([profiles["sourcesink_profile"] , sourcesink_profile])
profiles["sourcesink_profile"]
# %% [markdown]
# Now that we have created the profile, we need to create a config with the information that the created profile
# is going to be integrated into the model as fixed profile.

# %%
# "sourcesink_config.dat" (demand configuration)
sourcesink_config = pd.DataFrame(
    index=pd.MultiIndex.from_product([sets["set_nodesdata"], sets["set_yearssel"], ["Demand"], ["Elec"]])
)
sourcesink_config.loc[idx["DE_data", :, :, :], "usesFixedProfile"] = 1
sourcesink_config.dropna(inplace=True)

params["sourcesink_config"]  = pd.concat([params["sourcesink_config"] , sourcesink_config])
params["sourcesink_config"]
# %% [markdown]
# ### Add sources for fuels and sinks for carbon emissions
#
# Since CCGT uses CH4 as a fuel, we need to allow import of CH4 for the model region `DE_model` (since the technology is
# only installed there). This is very similar to the source-sink technology we used for the electrical demand. However,
# in this case we want to be able to import an unlimited amount of fuel at a fixed price of 0.0306 million EUR/GWh_ch.
# By adding a lower profile of 0, we ensure the model cannot export fuel to make money.

# %%
# "sourcesink_annualSum.dat"
# limiting the annual sum of fuel imports into a model region
sets["set_sourcesink_techs"].extend(["FuelImport"])
sourcesink_annualSum = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [sets["set_nodesdata"], sets["set_yearssel"], ["FuelImport"], ["CH4"]]
    )
)
sourcesink_annualSum.loc[idx["DE_data", :, :, :], "upper"] = np.inf
sourcesink_annualSum.dropna(inplace=True)

params["sourcesink_annualsum"]  = pd.concat([params["sourcesink_annualsum"] , sourcesink_annualSum])
params["sourcesink_annualsum"]
# %%
# "sourcesink_config.dat" (import configuration)
sourcesink_config = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [sets["set_nodesdata"], sets["set_yearssel"], ["FuelImport"], ["CH4"]]
    )
)
sourcesink_config.loc[idx["DE_data", :, :, :], "usesUpperSum"] = 1
sourcesink_config.loc[idx["DE_data", :, :, :], "usesLowerProfile"] = 1
sourcesink_config.dropna(inplace=True)

params["sourcesink_config"]  = pd.concat([params["sourcesink_config"] , sourcesink_config])
params["sourcesink_config"]
# %%
# "accounting_sourcesinkFlow.dat"
# setting a cost for methane imports
accounting_sourcesinkFlow = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["FuelCost"], ["global"], sets["set_yearssel"], ["FuelImport"], ["CH4"]]
    )
)
accounting_sourcesinkFlow["perFlow"] = 0.03060  # Mio EUR per GWh_ch CH4

params["accounting_sourcesinkflow"]  = pd.concat([params["accounting_sourcesinkflow"] , accounting_sourcesinkFlow])
params["accounting_sourcesinkflow"]
# %% [markdown]
# Similar to the fuel source we need to specify a sink for our carbon emissions. In this case we need to use negative
# values since the carbon is leaving our frame of accounting. So we specify a lower sum of -infinity and an upper
# profile of 0 (meaning we are not allowed to extract carbon out of the atmosphere). By changing the condition from
# -infinity to -100, we could also impose a carbon limit of 100 kilotonnes of CO2. Or we could add a new indicator
# "CarbonCost" (at the top) which accounts for the carbon flow out of the system and imposes an associated cost.

# %%
# "sourcesink_annualSum.dat"
# limiting annual sum of carbon emissions
sets["set_sourcesink_techs"].extend(["Emission"])
sourcesink_annualSum = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [sets["set_nodesdata"], sets["set_yearssel"], ["Emission"], ["CO2"]]
    )
)
sourcesink_annualSum.loc[idx["DE_data", :, :, :], "lower"] = -np.inf
sourcesink_annualSum.dropna(inplace=True)

params["sourcesink_annualsum"]  = pd.concat([params["sourcesink_annualsum"] , sourcesink_annualSum])
params["sourcesink_annualsum"] 
# %%
# "sourcesink_config.dat" (emission configuration)
sourcesink_config = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [sets["set_nodesdata"], sets["set_yearssel"], ["Emission"], ["CO2"]]
    )
)
sourcesink_config.loc[idx["DE_data", :, :, :], "usesLowerSum"] = 1
sourcesink_config.loc[idx["DE_data", :, :, :], "usesUpperProfile"] = 1
sourcesink_config.dropna(inplace=True)

params["sourcesink_config"]  = pd.concat([params["sourcesink_config"] , sourcesink_config])
params["sourcesink_config"]
# %% [markdown]
# We have finished building our REMix data model now. In part b of this tutorial_01, we are looking into how we can
# execute it.


# %%
clean_model = {}
clean_model["parameters"] = {k:v.fillna(0) for k,v in model["parameters"].items() if not v.reset_index().empty}
clean_model["timeseries"] = {k:v.fillna(0) for k,v in model["timeseries"].items() if not v.empty}
clean_model["maps"] = {k:v.fillna(0) for k,v in model["maps"].items() if not v.reset_index().empty}
clean_model["sets"] = {k:v for k,v in model["sets"].items() if len(v) > 0}
# %%
scenario = ScenarioData.from_dataframes(clean_model)
# %%
