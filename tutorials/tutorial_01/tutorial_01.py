# %% [markdown]
# # Tutorial 1 (Base Tutorial)
#
# This is the first tutorial to introduce a way to set up a model in REMix. It presents a basic model with four regions
# including renewable energy sources, a conventional power plant technologies, an electrical demand and accounting for
# carbon emissions.
#
# This first base model will be used in later tutorials to build up on and include other energy system components (like
# energy storage and transportation) as well as technologies (e.g. electric vehicles) and concepts (e.g. demand
# response, resilience).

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
import matplotlib.pyplot as plt
# %% [markdown]
# ## Installation of REMix tools
#
# There are some dedicated functions written for the REMix modeling framework.
# These need to be installed in your Python environment for the following
# imports to work.
# %%
from misotools.misoio import runrealcmd
from misotools.remixgdx import oREMixGDX

# import the function to write out all dat files
p = pathlib.Path("../").absolute()
sys.path.append(p.as_posix())

from create_datFiles import (
    write_datFiles,
)  # FIXME: maybe package one day and include in remixtools (misotools)

# define often-used shortcut
idx = pd.IndexSlice

# defining paths to model folders
model_dir = "../../"
data_dir = "/data/"
result_dir = "/results/"
gams_dir = "C:/GAMS/34"  # depends on your local installation
os.environ["GAMS_DIR"] = gams_dir

# load input data
df_timeseries = pd.read_csv("../_input/timeseries.csv", index_col=0)
# %% [markdown]
# ## Setting up lists to include the model data
#
# For the setup of a model in REMix, preprocessing of data is necessary. To do that, the tutorials make use of Pandas
# DataFrames. These are separately set up and collected in lists, before these are being written to *.dat files that
# are used as input to the solver.
#
# For the creation of Pandas (pd) DataFrames, we will typically use the pd.DataFrame class. In addition, we use the
# pd.MultiIndex.from_product method to generate a multi-index (e.g. here 3 index layers with the first describing the
# indicator, the second describing the indicator used to derive the first indicator and third the years).
#
# In the following section, the lists to collect the DataFrames in are set up (empty). Not all of these lists we define
# in this section will be filled in this first tutorial. This is especially true for storage technologies and energy
# transportation. These two concepts (and more) will be introduced in later tutorials.
#
# If you do not provide a file (i.e. an empty list), REMix will just ignore this given feature and run anyway with the
# available files.
#
# If you are not yet familiar with the basic functions of Pandas, you can check out the 10-minute tutorial in the
# Pandas documentation: https://pandas.pydata.org/pandas-docs/stable/user_guide/10min.html

# %%
# Lists of DataFrames to later be filled
# converter
list_converter_activity_profile = []
list_converter_coef = []
list_converter_coef_profile = []
list_converter_techs = []
list_converter_units = []

# indicators
list_indicators_bounds = []
list_indicators_bounds_lines = []
list_indicators_convStartup = []
list_indicators_perAct = []
list_indicators_perConv = []
list_indicators_perDistance = []
list_indicators_perIndicator = []
list_indicators_perLine = []
list_indicators_perSourceSink = []
list_indicators_perStor = []

# source-sink
list_sourcesink_asum = []
list_sourcesink_cfg = []
list_sourcesink_ts = []

# storage
list_storage_size = []
list_storage_techs = []
list_storage_units = []
# transport
# # corridor parameters
list_transport_distance = []
list_transport_linkStartEnd = []
# # network parameters
list_transport_coef = []
list_transport_coefPerDist = []
list_transport_coefPerFlow = []
list_transport_gridseg = []
list_transport_lines = []
list_transport_reactance = []
list_transport_techs = []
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
df_nodesAggr = pd.DataFrame(
    [
        ["CH_data", "CH_model", 1],
        ["DE_data", "DE_model", 1],
        ["FR_data", "FR_model", 1],
        ["IT_data", "IT_model", 1],
    ]
)
df_nodesAggr.columns = ["nodesData", "nodesModel", "aggregate"]
df_nodesAggr.set_index(["nodesData", "nodesModel"], inplace=True)
df_nodesAggr["aggregate"] = ""
df_nodesAggr.columns = [""]

# Get the data and model regions based on the mapping
nodesData = list(sorted(set(df_nodesAggr.index.get_level_values(0))))
nodesModel = list(sorted(set(df_nodesAggr.index.get_level_values(1))))

# Set the years to be considered in the model and the years to be optimized
years = [1980, 1990, 2000, 2010, 2020, 2030, 2040, 2050]
yearsToCalc = [2030]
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
# Setting the objective function and indicator bounds
df_indicators_obj = pd.DataFrame(
    index=pd.MultiIndex.from_product([["global"], ["horizon"], ["SystemCost"]])
)
df_indicators_obj["obj"] = -1  # minimization of system costs
df_indicators_obj["discount"] = 0.07  # social discount rate for the indicators

list_indicators_bounds.append(df_indicators_obj)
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
# accounting per indicator, set up for all years to calculate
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
            yearsToCalc,  # we want the accounting to happen for all years we run the optimization for  # FIXME: can also ["horizon"] be set here?
        ]
    )
)

df_accounting_ind["perIndicator"] = 1

list_indicators_perIndicator.append(df_accounting_ind)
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
# setting technology parameters
df_converter_tech = pd.DataFrame(
    index=pd.MultiIndex.from_product([["CCGT", "PV", "Wind_onshore"], yearsToCalc])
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

list_converter_techs.append(df_converter_tech)
df_converter_tech
# %%
# defining upper and/or lower limits for converter technologies
df_converter_units = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["DE_data"], yearsToCalc, ["CCGT", "PV", "Wind_onshore"]]
    )
)

df_converter_units.loc[idx[:, :, "CCGT"], "unitsUpperLimit"] = 100  # GW_el
df_converter_units.loc[idx[:, :, "CCGT"], "unitsLowerLimit"] = 0  # GW_el
df_converter_units.loc[idx[:, :, "PV"], "unitsUpperLimit"] = 40  # GW_el
df_converter_units.loc[idx[:, :, "PV"], "unitsLowerLimit"] = 0  # GW_el
df_converter_units.loc[idx[:, :, "Wind_onshore"], "unitsUpperLimit"] = 60  # GW_el
df_converter_units.loc[idx[:, :, "Wind_onshore"], "unitsLowerLimit"] = 0  # GW_el

list_converter_units.append(df_converter_units)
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
# converter activities
df_converter_coef = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [
            ["CCGT", "PV", "Wind_onshore"],
            yearsToCalc,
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
list_converter_coef.append(df_converter_coef)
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
# Load in the DataFrame, select the demand column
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

list_converter_activity_profile.append(df_converter_act_profiles)
df_converter_act_profiles
# %%
# setting the costs of technologies
df_indicators_units = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["Invest", "OMFix"], ["global"], ["CCGT", "PV", "Wind_onshore"], yearsToCalc]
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
list_indicators_perConv.append(df_indicators_units)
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
# Load in the DataFrame, select the demand column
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

list_sourcesink_ts.append(df_demand_ts)
df_demand_ts
# %% [markdown]
# Now that we have created the time series, we need to create a config with the information that the created timeseries
# should go into the model as fixed profiles.
# %%
# demand configuration for "sourcesink_config.dat"
df_demand_cfg = pd.DataFrame(
    index=pd.MultiIndex.from_product([["DE_data"], yearsToCalc, ["Demand"], ["Elec"]])
)
df_demand_cfg["usesFixedProfile"] = 1

list_sourcesink_cfg.append(df_demand_cfg)
df_demand_cfg
# %% [markdown]
# ### Add sources for fuels and sinks for carbon emissions
#
# Since CCGT uses CH4 as a fuel, we need to allow import of CH4 for the model region DE_model (since the technology is
# only installed there). This is very similar to the source-sink technology we used for the electrical demand. However,
# in this case we want to be able to import an unlimited amount of fuel at a fixed price of 0.0306 million EU/ GWh_ch.
# By adding a lower profile of 0, we ensure the model cannot export fuel to make money.

# %%
# limiting the annual sum of fuel imports into a model region
df_fuel_avail_asum = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["DE_data"], yearsToCalc, ["FuelImport"], ["CH4"]]
    )
)
df_fuel_avail_asum["upper"] = np.inf

list_sourcesink_asum.append(df_fuel_avail_asum)
df_fuel_avail_asum
# %%
# defining configuration of fuel imports
df_fuel_avail_cfg = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["DE_data"], yearsToCalc, ["FuelImport"], ["CH4"]]
    )
)

df_fuel_avail_cfg["usesUpperSum"] = 1
df_fuel_avail_cfg["usesLowerProfile"] = 1

list_sourcesink_cfg.append(df_fuel_avail_cfg)
df_fuel_avail_cfg
# %%
# setting a cost for methane imports
df_fuel_cost = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["FuelCost"], ["global"], yearsToCalc, ["FuelImport"], ["CH4"]]
    )
)
df_fuel_cost["perFlow"] = 0.03060  # Mio EUR per GWh_ch CH4

list_indicators_perSourceSink.append(df_fuel_cost)
df_fuel_cost
# %% [markdown]
# Similar to the fuel source we need to specify a sink for our carbon emissions. In this case we need to use negative
# values since the carbon is leaving our frame of accounting. So we specify a lower sum of -infinity and an upper
# profile of 0 (meaning we are not allowed to extract carbon out of the atmosphere). By changing the condition from
# -infinity to -100, we could also impose a carbon limit of 100 kilotonnes of CO2. Or we could add a new indicator
# "CarbonCost" (at the top) which accounts for the carbon flow out of the system and imposes an associated cost.

# %%
# limiting annual sum of carbon emissions
df_carbon_emission_asum = pd.DataFrame(
    index=pd.MultiIndex.from_product([["DE_data"], yearsToCalc, ["Emission"], ["CO2"]])
)
df_carbon_emission_asum["lower"] = -np.inf

list_sourcesink_asum.append(df_carbon_emission_asum)
df_carbon_emission_asum
# %%
# emission configuration
df_carbon_emission_cfg = pd.DataFrame(
    index=pd.MultiIndex.from_product([["DE_data"], yearsToCalc, ["Emission"], ["CO2"]])
)

df_carbon_emission_cfg["usesLowerSum"] = 1
df_carbon_emission_cfg["usesUpperProfile"] = 1

list_sourcesink_cfg.append(df_carbon_emission_cfg)
df_carbon_emission_cfg
# %% [markdown]
# ## Running the model
#
# Up until here, we configured our model. In the following steps, .dat files are written, which are used as inputs to
# the GAMS optimization.
#
# Since we will use the model configuration of this first tutorial as a base for later tutorials, the following section
# is only executed if Tutorial 1 is run as main file (rather than imported into another script), which is enforced by
# `if __name__ =="__main__":`.

# %% [markdown]
# ### Appending the DataFrames
#
# In this section we collect the DataFrames from the previous sections and convert
# them to .dat files inside the folder which was specified in the beginning. Also
# note that most of the DataFrames will be rounded to 3 digits automatically before
# writing the files.

# %%
# run only if Tutorial 1 is executed as main script
if __name__ == "__main__":
    write_datFiles(
        scen_dir=data_dir,
        df_nodesAggr=df_nodesAggr,
        nodesData=nodesData,
        nodesModel=nodesModel,
        years=years,
        yearsToCalc=yearsToCalc,
        list_converter_units=list_converter_units,
        list_converter_techs=list_converter_techs,
        list_converter_coef=list_converter_coef,
        list_converter_coef_profile=list_converter_coef_profile,
        list_converter_activity_profile=list_converter_activity_profile,
        list_indicators_bounds=list_indicators_bounds,
        list_indicators_bounds_lines=list_indicators_bounds_lines,
        list_indicators_convStartup=list_indicators_convStartup,
        list_indicators_perAct=list_indicators_perAct,
        list_indicators_perConv=list_indicators_perConv,
        list_indicators_perDistance=list_indicators_perDistance,
        list_indicators_perIndicator=list_indicators_perIndicator,
        list_indicators_perLine=list_indicators_perLine,
        list_indicators_perSourceSink=list_indicators_perSourceSink,
        list_indicators_perStor=list_indicators_perStor,
        list_sourcesink_asum=list_sourcesink_asum,
        list_sourcesink_cfg=list_sourcesink_cfg,
        list_sourcesink_ts=list_sourcesink_ts,
        list_storage_units=list_storage_units,
        list_storage_techs=list_storage_techs,
        list_storage_size=list_storage_size,
        list_transport_coef=list_transport_coef,
        list_transport_coefPerDist=list_transport_coefPerDist,
        list_transport_coefPerFlow=list_transport_coefPerFlow,
        list_transport_distance=list_transport_distance,
        list_transport_gridseg=list_transport_gridseg,
        list_transport_lines=list_transport_lines,
        list_transport_linkStartEnd=list_transport_linkStartEnd,
        list_transport_reactance=list_transport_reactance,
        list_transport_techs=list_transport_techs,
    )
# %% [markdown]
# ### Executing optimization model in GAMS
#
# In this section, the model we built above is finally executed and optimized using GAMS. We do that from this
# Python script using the function "runrealcmd" from the REMix tools package. The model can also be optimized from
# a terminal of choice. To do this instead, open up a terminal and call the run_miso.gms file via the `gams`
# command, e.g.:
#
# ```
# cd /c/work/miso/miso-plain/
# gams run_miso.gms lo=3 --scendir=tutorials/tutorial_01/data/
# ```
#
# Be aware that the paths to the directories defined at the beginning of this tutorial are used to run the
# optimization. If the run fails, the reason might lie in a differing folder structure than defined in the REMix
# repository that you cloned.
#
# The (optional) arguments used in the GAMS call are explained below.

    # %%
    # running GAMS from a Python script
    runrealcmd(
        "cd {} && gams run_miso.gms lo=3 --scendir={} --resultdir={} --resultfile=tutorial_01 --postcalc=1 --roundts=1 --names=1".format(
            model_dir,
            "tutorials/tutorial_01" + data_dir,
            "tutorials/tutorial_01" + result_dir,
        )
    )
# %% [markdown]
# #### Explanation for command line arguments to GAMS function call
#
# `lo=3`: log option of GAMS; ensures that the output from GAMS will be visible in the terminal (`lo=4` will write out
# a log file)
#
# `--scendir=...` : instruction to look for *.dat files in a specific directory
#
# `--resultdir=...` : instruction to store the resulting *.gdx file in a specific directory
#
# `--resultfile=...` : allows to give a custom name to the output *.gdx file
#
# `--postcalc=1` : instruction to do a post-calculation
#
# `--names=1` : instruction to give out actual variable names in case of error messages
#
# `--roundts=1` : instruction to automatically round after-comma digits in large time series files where necessary to
# successfully read them in
#
# #### If the model is infeasible or a run crashes
#
# If you build a model on your own, it can always happen that it gets infeasible or the execution stops out of
# some other reason. In that case, you can refer to the `run_remix.lst` file and look for the error marker `****`.
#
# You can open that file in an editor (it will be stored in the model_dir) and look for the error message.
# Alternatively, you can also use the commandline tool grep to search for the pattern "**** Exec Error"  in the
# file to see what is wrong:
#
# `runrealcmd('grep "\*\*\*\* Exec Error" {}/run_remix.lst -C3'.format(model_dir))`
#
# You can try that out when doing the bonus tasks at the end of this tutorial.
#
#
# ## Evaluation of results
#
# We have now learned how to set up and run a basic energy system model in REMix that should have solved correctly.
#
# You can now open up the file `tutorial_01.gdx` in the results folder to see the results of the optimization. Try to
# find out the total system costs and how the system costs are split up between investment and fuel costs as well as
# how many gas turbines are required to fulfil the electricity demand at each hour of the year.
#
# Alternatively, you can use the code in the following sections for accessing the output files. Apart from examples on
# how to visualize chosen results with Python, some ideas on how to interpret them are given.
#
# First, we need to read in the results from the *.gdx file.

    # %%
    # read in the output *.gdx file from the optimization in GAMS
    dfs_results = oREMixGDX(filePath="." + result_dir + "/tutorial_01.gdx")
# %% [markdown]
# ### Evaluating converter capacities
#
# In a first step, we have a look at the installed capacities of the converter technologies in the model.

    # %%
    # convert converter capacities to a Pandas DataFrame
    df_caps = dfs_results["converter_caps"].to_dataframe("").copy()
    print(df_caps.loc[idx[:, :, :, "Elec", "total"], :])
# %% [markdown]
# ### Evaluating generation and demand profiles
#
# Similar to the capacities we can also check the hourly electricity generation and demand time series. Here we
# load the commodity balance, filter for all electricity generation and consumption technologies and plot the
# generation for one week in spring.

    # %%
    # convert commodity balances to a Pandas DataFrame
    df_commodities = dfs_results["commodity_balance"].to_dataframe("").copy()

    df_generation = (
        df_commodities[df_commodities > 0]
        .loc[idx[:, "DE_model", "2030", :, "Elec"], :]
        .dropna()
        .groupby(["timeModel", "techs"])
        .sum()
        .unstack("techs")
        .fillna(0)
    )
    df_generation.columns = df_generation.columns.get_level_values(1)

    df_demand = (
        df_commodities[df_commodities < 0]
        .loc[idx[:, "DE_model", "2030", :, "Elec"], :]
        .dropna()
        .groupby(["timeModel", "techs"])
        .sum()
        .unstack("techs")
        .fillna(0)
    )
    df_demand.columns = df_demand.columns.get_level_values(1)
# %% [markdown]
# Pandas allows us to get a quick statistical look into datasets via the .describe() method. This is especially
# helpful for timeseries data.
#
# Try to find out the average utilization of the renewable energy technologies and compare their generation to the
# theoretically possible maximum feed-in.

    # %%
    print(df_generation.describe())
# %% [markdown]
# Another helpful tool for analyzing the system operation is running averages. Here we use Pandas to calculate the
# running average per week (168 hours) in order to find out the week with the highest and lowest PV feed-in and
# plot both to get a visual impression of the hourly system operation.

    # %%
    # Finding out the week with the highest / lowest feed-in can be done by applying a rolling mean with an interval of
    # 168 hours (the result of the calculation outputs the last hour of the interval)
    print(
        df_generation["PV"].rolling(168).mean().argmax()
    )  # hour with the highest electricity feed-in
    print(
        df_generation["PV"].rolling(168).mean().argmin()
    )  # hour with the lowest electricity feed-in
    # %%
    # plotting week with highest electricity feed-in
    timeslice = range(4435 - 168, 4435)

    fig, ax1 = plt.subplots(figsize=(10, 6))
    ax1.set_title("Week with the highest renewable feed-in")
    df_generation.iloc[timeslice].plot.area(stacked=True, ax=ax1)
    plt.legend(loc=(0.0, 1.05))
    plt.ylabel("Generation in GWh_el")

    ax2 = ax1.twinx()
    df_demand.iloc[timeslice].mul(-1).plot(
        kind="line", stacked=True, ax=ax2, color="black"
    )
    plt.legend(loc=(0.8, 1.05))
    plt.ylabel("Demand in GWh_el")
    ax2.set_ylim(ax1.get_ylim())

    fig.subplots_adjust(bottom=0.1 * df_demand.index.nlevels)
    plt.show()
    # %%
    # plotting week with highest electricity feed-in
    timeslice = range(616 - 168, 616)

    fig, ax1 = plt.subplots(figsize=(10, 6))
    ax1.set_title("Week with the lowest renewable feed-in")
    df_generation.iloc[timeslice].plot.area(stacked=True, ax=ax1)
    plt.legend(loc=(0.0, 1.05))
    plt.ylabel("Generation in GWh_el")

    ax2 = ax1.twinx()
    df_demand.iloc[timeslice].mul(-1).plot(
        kind="line", stacked=True, ax=ax2, color="black"
    )
    plt.legend(loc=(0.8, 1.05))
    plt.ylabel("Demand in GWh_el")
    ax2.set_ylim(ax1.get_ylim())

    fig.subplots_adjust(bottom=0.1 * df_demand.index.nlevels)
    plt.show()
# %% [markdown]
# ## Bonus tasks
#
# ### (1) Error handling - Part 1: Using the *.lst file
#
# There are two different kinds of errors a model can have: (i) errors in the structure of the model; and (ii) errors
# deriving from infeasibilities which make the model not solvable. In this first bonus task, we look at the first
# category.
#
# #### (1.1) Running a model with a mistake in a *.dat file
#
# It is handy to have an idea of how to find and handle error messages in REMix. We will produce such an error in
# this first bonus task. To do so, change the word "lifeTime" in line 234 to "lifetime", for example. Afterwards,
# run the model again. It won't solve but give you a `*** Status: Compilation error(s)` message in the log which is
# terminal output. Find that message.
#
# #### (1.2) Finding the error
#
# The status message is not very helpful in figuring out what might have gone wrong with your model. The *.lst file
# can be, however. Access the *.lst file as described above when introducing how to run the GAMS model. You can try
# out both presented possibilies.
#
# #### (1.3) Understanding the error 1
#
# If you caused the error proposed in task (1.1), you will find the following error in the *.lst file:
#
# ```
# 1714  ,,lifeTime,activityUpperLimit,lifetime
# ****                                       $172
# **** LINE      1 INCLUDE     C:\work\miso\miso-plain\225d\/converter_techparam.csv
# **** LINE     79 INCLUDE     C:\work\miso\miso-plain\/model/core_converter.gms
# **** LINE     24 INCLUDE     C:\work\miso\miso-plain\/model/framework_miso.gms
# **** LINE     22 INPUT       C:\work\miso\miso-plain\run_miso.gms
# **** 172  Element is redefined
# ```
#
# The position of the dollar sing ("$") followed by a number will always tell you where the error occurred. In this
# case, the solver does not seem to be happy about the word "lifetime" and tells you (in the bottom-most line) that
# an "Element is redefined" (which is the description of error number 172).
#
# You can also see in which file the error occurred. Here, it is in "converter_techparam.csv" (during the GAMS call,
# the *.dat files we created are converted to *.csv files). This will in some cases already help you to understand
# your mistake.
#
# #### (1.4) Understanding the error 2
#
# If the method presented in task (1.3) does not suffice to understand the error in the *.dat file, this might be
# because you are not sure how this file is supposed to look like correctly. Luckily, you can easily find that out
# by checking a correctly set-up model.
#
# You can find some in the folder `testing`, which includes most basic *.dat files for different functions for
# testing purposes. This folder is situated on the same layer as the `tutorials` folder.
#
# If you now go to, e.g., `testing/instances/minimal_lp/data`, you will find a lot of *.dat files, one of which
# called "converter_techParam.dat". Open it and compare it to the "converter_techParam.dat" in your data_dir. Now,
# you can see that there is a "lifetime" column too much in your *.dat file and realize that the "t" should be an
# upper-case letter.
#
#
# ### (2) Error handling - Part 2: Using the log (infeasibilities)
#
# In this second bonus task, we will have a look at infeasibilities and see how we can find and understand them.
#
# #### (2.1) Causing an infeasibility and finding the error message
#
# In order to see an example of a model that is infeasible to solve, set the upper limit for the CCGT plant to 1 GW.
# After you have done that, run the model again and look for the infeasibility message in the terminal output. It should
# read:
#
# `Row 'c16' infeasible, all entries at implied bounds.`
#
# Well, this is mighty unhelpful, you might think. It is indeed. However, there is a way to make this message much more
# meaningful.
#
# N.B.: In case you have wondered: you will also get a "KeyError" if you run the full script. This error happens in the
# evaluation part of the tutorial, however, and is just a consequence of the infeasibility caused above.
#
# #### (2.2) Understanding the infeasibility
#
# We can get a much more meaningful infeasibility message by changing just one thing, which is by including `--names=1`
# as command line option to the GASM function call. Include this argument in line 545, run the model again and look
# again for the infeasibility message. It should now read:
#
# `Row 'Eq_converter_activityUpperLimit(t0001,DE_model,2030,CCGT,2030)' infeasible, all entries at implied bounds.`
#
# Nice! This is something we can work with! So, the problem is in the equation for the activityUpperLimit of a
# converter. If we read on, we can read that this converter is the CCGT plant, which is no surprise, since we have just
# changed its maximum installable capacity to 1 GW, which does not seem to be enough.
#
# We can also learn that the infeasibility already happens in the first time step, in the model region "DE_model" for
# the optimization year 2030.
#
# #### (2.3) Giving out a dedicated log file
#
# You might have wondered why the *.lst file that we used in bonus task 1 is not helpful at all here. It will only tell
# you about a "normal completion" of the model run, and apart from that only that the model status is "infeasible".
#
# If you find the terminal output unsufficient to work with, there is the possibility to get a dedicated log file that
# will show the infeasibility message. This, again, can be done using a command line option.
#
# If you would like REMix to store a `run_remix.log` file for you, just change the command line argument "lo=3" to
# "lo=4". After another model run, you will find the log file in the same folder as the *.lst file. Its contents should
# already be familiar to you from the terminal outputs of the previous model runs.
#
#
# ### (3) Adding a new technology for wind offshore
#
# In addition to photovoltaic and wind onshore, we can also implement offshore wind energy in a similar fashion.
# Just use the timeseries you find for "Wind_onshore" in the timeseries.csv file and multiply all its values with
# a factor of 1.2 and name the new column "Wind_offshore" (for example).
#
# After you have added the new technology, check how the system costs have changed due to the addition.
#
# You can assume the following techno-economical data:
#
# ```
# Life time: 20 years
#
# Elec output per hour and unit: 1 GWh_el
#
# Investment cost:  2550.0 Mio EUR / unit
# Amortisation time: 25 years
# Interest rate: 4.8 %
# Fix operation and maintenance cost: 67.5 Mio EUR / year and unit
# ```
#
# Also take a look at the dispatch behavior for the week with the highest / lowest total renewable energy
# generation (you can sum up the PV and Wind generation time series before calculating the running average).
#
#
# ### (4) Analyse the effects of integration of renewable energies
#
# Try to find out the contribution of the renewable technologies on the overall energy system. Look for the
# following indicators and fill the table:
#
# - Renewable energy share (fraction of renewable generation to overall annual electricity demand)
# - Carbon emission (in kt of CO2)
# - Total system cost (in Mio EUR)
#
#
# |                    | No renewable soures | PV only | Wind only | PV and Wind |
# |--------------------|---------------------|---------|-----------|-------------|
# | Renewable share    |                     |         |           |             |
# | CO2 emissions      |                     |         |           |             |
# | Total system costs |                     |         |           |             |
#
#
# Hint: You can quickly disable individual technologies by setting the unitsUpperLimit to 0.
#
# ## Closing remarks
#
# This concludes the first REMix tutorial. You should now be familiar with using renewable energy sources within REMix.
# In the upcoming tutorials, we will introduce storage technologies and energy transporation to the model to get
# flexibility into the modeled energy system.
#
#
#
# For a sample solution to the bonus tasks, you can refer to the dedicated part in the REMix documentation.
# # FIXME: put in link here

    # %%
