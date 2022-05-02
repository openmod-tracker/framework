# %% [markdown]
# # Tutorial 2 - part a: setting up the model
#
# In this tutorial we have a closer look at **storage technologies**. In the first tutorial we had renewable energies in
# the system and checked two weeks with the highest and lowest renewable generation. The feed-in from renewable
# energies was mainly limited by the feed-in time series. As a next step, in this tutorial we include technologies to
# store the electrical energy from the volatile renewable sources and thus add a flexibility.
#
# As mentioned during tutorial_01, we will use it as a base model here by simply importing the REMixStructure object "m"
# filled from that tutorial and adding a storage technology to it.

# %%
# import dependencies
import os
import sys
import pathlib
import pandas as pd

# import the function to write out all *.dat files
p = pathlib.Path("../").absolute()
sys.path.append(p.as_posix())

# load REMixStructure object "m" for the base model from tutorial_01a_build.py
p1 = pathlib.Path("../tutorial_01/").absolute()
sys.path.append(p1.as_posix())
from tutorial_01a_build import m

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
# script to write the *.dat files with the model definition and start a GAMS optimization run (part b).
