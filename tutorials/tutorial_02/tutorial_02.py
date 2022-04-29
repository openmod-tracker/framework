# %% [markdown]
# # Tutorial 2: Storage technologies
#
# In this tutorial we have a closer look at storage technologies. In the first tutorial we had renewable energies in
# the system and checked two weeks with the highest and lowest renewable generation. The feed-in from renewable
# energies was mainly limited by the feed-in time series. As a next step, in this tutorial we include technologies to
# store the electrical energy from the volatile renewable sources and thus add a flexibility.
#
# As mentioned in tutorial_01, we will use it as a base model here by simply importing the REMixStructure object "m"
# filled from that tutorial and adding a storage technology to it.

# %%
# import dependencies
import os
import sys
import pathlib
import pandas as pd
import matplotlib.pyplot as plt
from misotools.misoio import runrealcmd
from misotools.remixgdx import oREMixGDX

# import the function to write out all *.dat files
p = pathlib.Path("../").absolute()
sys.path.append(p.as_posix())

from REMixClasses import REMixDatFiles

# load REMixStructure object "m" for the base model from tutorial_01.py
p1 = pathlib.Path("../tutorial_01/").absolute()
sys.path.append(p1.as_posix())
from tutorial_01 import m

# loading paths to model directories from config.yaml (saved in base model)
model_dir = m.config["system"]["modelDirectory"]
data_dir = m.config["system"]["dataDirectory"]
result_dir = m.config["system"]["resultDirectory"]
gams_dir = m.config["system"]["gamsDirectory"]
os.environ["GAMS_DIR"] = gams_dir

# define often-used shortcut
idx = pd.IndexSlice
# %% [markdown]
# ## Adding a storage technology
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
# "converter_techParam.dat"
df_storage_converter_tech = pd.DataFrame(
    index=pd.MultiIndex.from_product([["Battery"], m.yearsToCalc])
)
df_storage_converter_tech.loc[idx[["Battery"], :], "lifeTime"] = 25
df_storage_converter_tech.loc[idx[["Battery"], :], "activityUpperLimit"] = 1

m.list_converter_techs.append(df_storage_converter_tech)
df_storage_converter_tech
# %%
# "converter_capacityParam.dat"
df_storage_converter_units = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["CH_data", "DE_data", "FR_Data", "IT_data"], m.yearsToCalc, ["Battery"]]
    )
)
df_storage_converter_units.loc[
    idx["DE_data", :, "Battery"], "unitsUpperLimit"
] = 30  # GWh_el
df_storage_converter_units.dropna(inplace=True)

m.list_converter_units.append(df_storage_converter_units)
df_storage_converter_units
# %% [markdown]
# In contrast to the previous modeling of converter units for conventional power plants, we now need to define a
# reversible activity. In this example, we can both charge and discharge our lithium-ion battery with the same power
# unit. Therefore, we add both activities---"Charge" and "Discharge"---and use the coefficients to model the
# corresponding losses.
#
# We can also use two different converters for charging and discharging. This is necessary when wanting to better
# represent the real-world difference between the turbine and optional pumps in hydroelectric power plants for example.
# These can then also have different rated powers.
#
# Here, we fill the two activities of our single converter unit for charging and discharging so that each process has an
# efficiency of 95 %.

# %%
# "converter_coefficient.dat"
df_storage_converter_coef = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["Battery"], m.yearsToCalc, ["Charge", "Discharge"], ["Elec", "Elec_LiIon"]]
    )
)

df_storage_converter_coef.loc[
    idx["Battery", :, "Charge", "Elec"], "coefficient"
] = -1  # GWh_el
df_storage_converter_coef.loc[
    idx["Battery", :, "Charge", "Elec_LiIon"], "coefficient"
] = 0.95  # GWh_el in LiIon
df_storage_converter_coef.loc[
    idx["Battery", :, "Discharge", "Elec"], "coefficient"
] = 1  # GWh_el
df_storage_converter_coef.loc[
    idx["Battery", :, "Discharge", "Elec_LiIon"], "coefficient"
] = -1.05  # GWh_el in LiIon
df_storage_converter_coef.dropna(how="all", inplace=True)

m.list_converter_coef.append(df_storage_converter_coef)
df_storage_converter_coef
# %%
# "accounting_converterUnits.dat"
df_indicators_units = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["Invest", "OMFix"], ["global"], ["Battery"], m.yearsToCalc]
    )
).sort_index()

df_indicators_units.loc[
    idx["Invest", "global", "Battery", 2030], "perUnitBuild"
] = 50  # Mio EUR / unit
df_indicators_units.loc[
    idx["Invest", "global", "Battery", 2030], "useAnnuity"
] = 1  # binary yes/no
df_indicators_units.loc[
    idx["Invest", "global", "Battery", 2030], "amorTime"
] = 25  # years
df_indicators_units.loc[
    idx["Invest", "global", "Battery", 2030], "interest"
] = 0.06  # percent
df_indicators_units.loc[
    idx["OMFix", "global", "Battery", 2030], "perUnitTotal"
] = 0.75  # Mio. EUR per unit and year
df_indicators_units.fillna(0, inplace=True)

m.list_indicators_perConv.append(df_indicators_units)
df_indicators_units
# %% [markdown]
# ### The storage reservoir
#
# The storage features are always connected to a node and commodity combination and allow storing the connected
# commodity freely up to the rated capacity of the storage reservoir. We account for storage units in the same manner
# as for converter units and use a rated capacity to connect the units to a commodity and size. Storage technologies
# and converter technologies have the same name to make it easier to represent them as the same technology.

# %%
# "storage_techParam.dat"
df_storage_reservoir_tech = pd.DataFrame(
    index=pd.MultiIndex.from_product([["Battery"], m.yearsToCalc])
)
df_storage_reservoir_tech.loc[idx[["Battery"], :], "lifeTime"] = 25
df_storage_reservoir_tech.loc[idx[["Battery"], :], "levelUpperLimit"] = 1

m.list_storage_techs.append(df_storage_reservoir_tech)
df_storage_reservoir_tech
# %%
# "storage_reservoirParam.dat"
# installed storage reservoir units
df_storage_reservoir_units = pd.DataFrame(
    index=pd.MultiIndex.from_product([["DE_data"], m.yearsToCalc, ["Battery"]])
)
df_storage_reservoir_units.loc[idx[:, :, "Battery"], "unitsUpperLimit"] = 30  # GW

m.list_storage_units.append(df_storage_reservoir_units)
df_storage_reservoir_units
# %% [markdown]
# Now we need to associate the storage units with a commodity and a rated capacity.

# %%
# "storage_sizeParam.dat"
# size of each storage unit
df_storage_reservoir_size = pd.DataFrame(
    index=pd.MultiIndex.from_product([["Battery"], m.yearsToCalc, ["Elec_LiIon"]])
)
df_storage_reservoir_size.loc[idx["Battery", :, "Elec_LiIon"], "size"] = 8  # GWh_ch
df_storage_reservoir_size.dropna(inplace=True)

m.list_storage_size.append(df_storage_reservoir_size)
df_storage_reservoir_size
# %%
# "accounting_storageUnits.dat"
# accounting for costs of storage
df_storage_reservoir_cost = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["Invest", "OMFix"], ["global"], ["Battery"], m.yearsToCalc]
    )
)

df_storage_reservoir_cost.loc[idx["Invest", :, :, :], "perUnitBuild"] = (
    105.5 * 8
)  # Since our storage unit can store 8 GWh we need to scale the Mio  EUR / GWh value with 8
df_storage_reservoir_cost.loc[idx["Invest", :, :, :], "useAnnuity"] = 1
df_storage_reservoir_cost.loc[idx["Invest", :, :, :], "amorTime"] = 25
df_storage_reservoir_cost.loc[idx["Invest", :, :, :], "interest"] = 0.06
df_storage_reservoir_cost.loc[idx["OMFix", :, :, :], "perUnitTotal"] = 105.5 * 8 * 0.015
df_storage_reservoir_cost.fillna(0, inplace=True)

m.list_indicators_perStor.append(df_storage_reservoir_cost)
df_storage_reservoir_cost

# %% [markdown]
# That's it. We have successfully added a lithium-ion battery as storage technology to our model. We can now run the
# script to write the *.dat files with the model definition and start a GAMS optimization run.
#
# ## Writing *.dat files and running the GAMS optimization
# %%
# writing *.dat files to `tutorial_02/data/` directory
REMixDatFiles(m)

# create results directory if not existing yet
if not os.path.exists(result_dir):
    os.makedirs(result_dir)
# running GAMS from a Python script
runrealcmd(
    "cd {} && gams run_miso.gms lo=3 --scendir={} --resultdir={} --resultfile=tutorial_02 --postcalc=1 --roundts=1 --names=1".format(
        model_dir,
        "tutorials/tutorial_02" + data_dir.split(".")[1],
        "tutorials/tutorial_02" + result_dir.split(".")[1],
    )
)
# %% [markdown]
# ## Evaluation of results
#
# As in tutorial_01, we want to have a quick look at the optimization results. The first part will be an overview of
# installed capacities again, in the second part we will have a look at the influence that the battery has on the
# generation profiles.

# %%
# read in the output *.gdx file from the optimization in GAMS
dfs_results = oREMixGDX(filePath=result_dir + "tutorial_02.gdx")
# %% [markdown]
# ### Evaluating converter capacities

# %%
# convert converter capacities to a Pandas DataFrame
df_caps = dfs_results["converter_caps"].to_dataframe("").copy()
print(df_caps.loc[idx[:, :, :, "Elec", "total"], :])
# %% [markdown]
# ### Evaluating generation profiles with storage possibility
#
# In this tutorial, we are having a look at the generation profiles to evaluate the use of batteries in the model
# we have set up. We are using it for the weeks with the highest and lowest usage of batteries. Additionally,
# we are also plotting the respective storage levels during these weeks.

# %%
# convert commodity balances to a Pandas DataFrame
df_commodities = dfs_results["commodity_balance"].to_dataframe("").copy()

# filter for all electricity balances
df_elec = (
    df_commodities.loc[idx[:, "DE_model", "2030", :, "Elec"], :]
    .dropna()
    .groupby(["timeModel", "techs"])
    .sum()
    .unstack("techs")
    .fillna(0)
)
df_elec.columns = df_elec.columns.get_level_values(1)
df_elec = df_elec.loc[:, (df_elec != 0).any()]  # drop columns with only zeros
# %%
# electricity demand
df_demand = df_elec.copy().loc[idx[:], "Demand"]

# generating electricity
df_positive = df_elec.copy().drop(columns=["Demand"])
df_positive = df_positive[df_positive > 0].fillna(0)

# consuming electricity
df_negative = df_elec.copy().drop(columns=["Demand"])
df_negative = df_negative[df_negative < 0].fillna(0)
# %%
# Finding out the week with the highest / lowest usage of lithium-ion batteries can be done by applying a rolling mean
# with an interval of 168 hours (the result of the calculation outputs the last hour of the interval).
print(
    "The week with the highest usage of lithium-ion batteries ends in hour {}.".format(
        df_positive[["Battery"]].sum(axis=1).rolling(168).mean().argmax()
    )
)
print(
    "The lowest usage is in the week before hour {}.".format(
        df_positive[["Battery"]].sum(axis=1).rolling(168).mean().argmin()
    )
)
# %%
# reading in data for plotting storage levels
df_storlvl = dfs_results["storage_level_out"].to_dataframe("").copy()
df_storlvl = df_storlvl.unstack(3).droplevel([1, 2, 3])
df_storlvl.columns = df_storlvl.columns.get_level_values(1)
# %%
# week with the highest usage of batteries
timeslice = range(8692 - 168, 8692)

fig, ax1 = plt.subplots(figsize=(10, 6))
ax1.set_title("Week with the highest usage of batteries")
df_positive.iloc[timeslice].plot.area(stacked=True, ax=ax1)
plt.legend(loc=(0.0, 1.05))
plt.ylabel("Generation in GWh_el")

ax2 = ax1.twinx()
df_demand.iloc[timeslice].mul(-1).plot(kind="line", stacked=True, ax=ax2, color="black")
plt.legend(loc=(0.8, 1.05))
plt.ylabel("Demand in GWh_el")
ax2.set_ylim(ax1.get_ylim())

fig.subplots_adjust(bottom=0.1 * df_demand.index.nlevels)
# %%
# plotting the storage level during the week with the highest battery usage
fig, ax1 = plt.subplots(figsize=(10, 6))
ax1.set_title("Storage level during week with the highest usage of batteries")
df_storlvl.iloc[timeslice].plot.line(stacked=True, ax=ax1)
plt.legend(loc=(0.0, 1.05))
plt.ylabel("Storage level in GWh_el")

fig.subplots_adjust(bottom=0.1 * df_storlvl.index.nlevels)
# %%
# week with the lowest usage of batteries
timeslice = range(714 - 168, 714)

fig, ax1 = plt.subplots(figsize=(10, 6))
ax1.set_title("Week with the lowest usage of batteries")
df_positive.iloc[timeslice].plot.area(stacked=True, ax=ax1)
plt.legend(loc=(0.0, 1.05))
plt.ylabel("Generation in GWh_el")

ax2 = ax1.twinx()
df_demand.iloc[timeslice].mul(-1).plot(kind="line", stacked=True, ax=ax2, color="black")
plt.legend(loc=(0.8, 1.05))
plt.ylabel("Demand in GWh_el")
ax2.set_ylim(ax1.get_ylim())

fig.subplots_adjust(bottom=0.1 * df_demand.index.nlevels)
# %%
# plotting the storage level during the week with the lowest battery usage
fig, ax1 = plt.subplots(figsize=(10, 6))
ax1.set_title("Storage level during week with the lowest usage of batteries")
df_storlvl.iloc[timeslice].plot.line(stacked=True, ax=ax1)
plt.legend(loc=(0.0, 1.05))
plt.ylabel("Storage level in GWh_el")

fig.subplots_adjust(bottom=0.1 * df_storlvl.index.nlevels)
plt.show()
# %% [markdown]
# ## Bonus tasks
#
# The bonus tasks are about analysing the effects of the integration of the lithium-ion batteries on the optimal energy
# system. We will also attempt a little sensitivity analysis to find out how costs for storage units influence the
# optimal system setup.
#
# ### (1) Analyze the effects of integration of storages
#
# - Renewable energy share (fraction of renewable generation to overall annual electricity demand)
# - Carbon emission (in kt of CO2)
# - Total system cost (in Mio EUR)
#
#
# |                   | PV and Wind + no storages | PV only + storages | Wind only + storages | PV and Wind + storages |
# |-------------------|---------------------------|--------------------|----------------------|------------------------|
# | Renewable share   |                           |                    |                      |                        |
# | CO2 emissions     |                           |                    |                      |                        |
# | Total system costs|                           |                    |                      |                        |
#
#
# ### (2) Analyze the cost sensitivity of the storage reservoirs
#
# The main cost driver for lithium-ion batteries is the storage capacity itself, since the remaining power electronics
# is quite cheap. There are other storage types such as vanadium-redox-flow batteries which show a different behavior
# with expensive membranes for the charging and discharging but very cheap reservoir costs.
#
# Try reducing the specific reservoir costs of the lithium-ion storage (with the current restrictions we allow up to
# 30*8 = 240 GWh of reservoir capacity). See, what effect this has on the indicators you assessed in task 1.
#
#
# ### (3) Adding a second storage technology
#
# Instead of modifying the techno-economical parameters of the lithium-ion batteries, we can also see what the optimal
# system looks like if we let the system choose between two different storage options. For that purpose try adding a
# second storage technology called VRFB (vanadium redox flow battery) to the model. You can assume the following data:
#
# ```
# Life time: 25 years
#
# Charging / discharging efficiency: 91 %
#
# Investment charging unit: 200 million EUR/GW
# Amortization time: 20 years
# Interest rate: 6 %
# Fixed cost storage unit: 6 million EUR per year and unit
#
# Investment storage unit: 35 million EUR/GWh
# Amortization time: 20 years
# Interest rate: 6 %
# Fixed cost storage unit: 1.05 million EUR per year and unit
# ```
#
# After the integration, run the model again and see the effects on the indicators assessed in task 1.
#
#
#
# For a sample solution to the bonus tasks, you can refer to the dedicated part in the REMix documentation.
#
#
# ## Closing remarks
#
# This concludes the second tutorial. You should now be familiar with implementing energy storage units in a REMix
# model. In the following tutorial, we will look at how to add a simple transportation network to the model.

# %%
