# %% [markdown]
# # Tutorial 2 - part a: setting up the model
#
# In this tutorial we have a closer look at **storage technologies**. In the first tutorial we had renewable energies in
# the system and checked two weeks with the highest and lowest renewable generation. The feed-in from renewable
# energies was mainly limited by the feed-in profiles. As a next step, in this tutorial we include technologies to
# store the electrical energy from the volatile renewable sources and thus add a flexibility.
#
# As mentioned during tutorial_01, we will use it as a base model here by simply importing the REMixStructure object `m`
# filled from that tutorial and adding a storage technology to it.

# %%
# load REMixStructure object `m` for the base model from `tutorial_01a_build.py`
import sys
import pathlib
p1 = pathlib.Path("../tutorial_01/").absolute()
sys.path.append(p1.as_posix())

from tutorial_01a_build import m

# importing other dependencies
import pandas as pd

# loading paths to model directories from config.yaml (saved in base model)
model_dir = m.config["system"]["modelDirectory"]
data_dir = m.config["system"]["dataDirectory"]
result_dir = m.config["system"]["resultDirectory"]

# define often-used shortcut
idx = pd.IndexSlice
# %% [markdown]
# ## Adding a storage technology
#
# After loading the model and dependencies from our base model (i.e. `tutorial_01.py`), we can now simply add the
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
converter_techParam = pd.DataFrame(
    index=pd.MultiIndex.from_product([["Battery"], m.list_yearsToCalc])
)
converter_techParam.loc[idx[["Battery"], :], "lifeTime"] = 25
converter_techParam.loc[idx[["Battery"], :], "activityUpperLimit"] = 1

m.list_converter_techParam.append(converter_techParam)
converter_techParam
# %%
# "converter_capacityParam.dat"
converter_capacityParam = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.list_nodesData, m.list_yearsToCalc, ["Battery"]]
    )
)
converter_capacityParam.loc[
    idx["DE_data", :, "Battery"], "unitsUpperLimit"
] = 30  # GW_el
converter_capacityParam.dropna(inplace=True)

m.list_converter_capacityParam.append(converter_capacityParam)
converter_capacityParam
# %% [markdown]
# In contrast to the previous modeling of converter units for conventional power plants, we now need to define a
# reversible activity. In this example, we can both charge and discharge our lithium-ion battery with the same power
# unit. Therefore, we add both activities---`Charge` and `Discharge`---and use the coefficients to model the
# corresponding losses.
#
# We can also use two different converters for charging and discharging. This is necessary when wanting to better
# represent the real-world difference between the turbine and optional pumps in hydroelectric power plants for example.
# These can then also have different rated powers.
#
# A storage in REMix per definition has the same input and output commodity. To be able to account for storage losses,
# it is necessary to define a dummy commodity (here called `Elec_LiIon`), which is only used inside that one technology.
#
# In this tutorial, we fill the two activities of our single converter unit for charging and discharging so that each
# process has an efficiency of 95 %.

# %%
# "converter_coefficient.dat"
converter_coefficient = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["Battery"], m.list_yearsToCalc, ["Charge", "Discharge"], ["Elec", "Elec_LiIon"]]
    )
)

converter_coefficient.loc[
    idx["Battery", :, "Charge", "Elec"], "coefficient"
] = -1  # GW_el
converter_coefficient.loc[
    idx["Battery", :, "Charge", "Elec_LiIon"], "coefficient"
] = 0.95  # GW_el in LiIon
converter_coefficient.loc[
    idx["Battery", :, "Discharge", "Elec"], "coefficient"
] = 1  # GW_el
converter_coefficient.loc[
    idx["Battery", :, "Discharge", "Elec_LiIon"], "coefficient"
] = -1.05  # GW_el in LiIon
converter_coefficient.dropna(how="all", inplace=True)

m.list_converter_coefficient.append(converter_coefficient)
converter_coefficient
# %%
# "accounting_converterUnits.dat"
accounting_converterUnits = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["Invest", "OMFix"], ["global"], ["Battery"], m.list_yearsToCalc]
    )
).sort_index()

accounting_converterUnits.loc[
    idx["Invest", "global", "Battery", 2030], "perUnitBuild"
] = 50  # million EUR / unit
accounting_converterUnits.loc[
    idx["Invest", "global", "Battery", 2030], "useAnnuity"
] = 1  # binary yes/no
accounting_converterUnits.loc[
    idx["Invest", "global", "Battery", 2030], "amorTime"
] = 25  # years
accounting_converterUnits.loc[
    idx["Invest", "global", "Battery", 2030], "interest"
] = 0.06  # percent/100
accounting_converterUnits.loc[
    idx["OMFix", "global", "Battery", 2030], "perUnitTotal"
] = 0.75  # million EUR per unit and year
accounting_converterUnits.fillna(0, inplace=True)

m.list_accounting_converterUnits.append(accounting_converterUnits)
accounting_converterUnits
# %% [markdown]
# ### The storage reservoir
#
# The storage features are always connected to a node and commodity combination and allow storing the connected
# commodity freely up to the rated capacity of the storage reservoir. We account for storage units in the same manner
# as for converter units and use a rated capacity to connect the units to a commodity and size. Storage technologies
# and converter technologies have the same name to make it easier to represent them as the same technology.

# %%
# "storage_techParam.dat"
storage_techParam = pd.DataFrame(
    index=pd.MultiIndex.from_product([["Battery"], m.list_yearsToCalc])
)
storage_techParam.loc[idx[["Battery"], :], "lifeTime"] = 25
storage_techParam.loc[idx[["Battery"], :], "levelUpperLimit"] = 1

m.list_storage_techParam.append(storage_techParam)
storage_techParam
# %% [markdown]
# For the storage size, we need to associate a commodity (here "Elec_LiIon") and a rated capacity for every storage
# reservoir unit.

# %%
# "storage_sizeParam.dat"
# size of each storage unit
storage_sizeParam = pd.DataFrame(
    index=pd.MultiIndex.from_product([["Battery"], m.list_yearsToCalc, ["Elec_LiIon"]])
)
storage_sizeParam.loc[idx["Battery", :, "Elec_LiIon"], "size"] = 8  # GWh_ch / unit
storage_sizeParam.dropna(inplace=True)

m.list_storage_sizeParam.append(storage_sizeParam)
storage_sizeParam
# %% [markdown]
# Now we can set the storage reservoir upper limit to 30 units for a speific model region, therefore the model can
# build up to 240 GWh_ch of storage reservoir (8 GWh_ch / unit * 30 units = 240 GWh_ch).

# %%
# "storage_reservoirParam.dat"
# installed storage reservoir units
storage_reservoirParam = pd.DataFrame(
    index=pd.MultiIndex.from_product([m.list_nodesData, m.list_yearsToCalc, ["Battery"]])
)
storage_reservoirParam.loc[idx["DE_data", :, "Battery"], "unitsUpperLimit"] = 30  # units

m.list_storage_reservoirParam.append(storage_reservoirParam)
storage_reservoirParam
# %%
# Now we can set the storage reservoir upper limit to 30 units, therefore the model can build up to 240 GWh_ch of storage reservoir (8 GWh_ch / unit * 30 units = 240 GWh_ch).
# %%
# "storage_reservoirParam.dat"
# installed storage reservoir units
storage_reservoirParam = pd.DataFrame(
    index=pd.MultiIndex.from_product([m.list_nodesData, m.list_yearsToCalc, ["Battery"]])
)
storage_reservoirParam.loc[idx["DE_data", :, "Battery"], "unitsUpperLimit"] = 30  # units

m.list_storage_reservoirParam.append(storage_reservoirParam)
storage_reservoirParam


# %%
# "accounting_storageUnits.dat"
# accounting for costs of storage
accounting_storageUnits = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["Invest", "OMFix"], ["global"], ["Battery"], m.list_yearsToCalc]
    )
)

accounting_storageUnits.loc[idx["Invest", :, :, :], "perUnitBuild"] = (
    105.5 * 8
)  # Since our storage unit can store 8 GWh we need to scale the million EUR / GWh value with 8
accounting_storageUnits.loc[idx["Invest", :, :, :], "useAnnuity"] = 1
accounting_storageUnits.loc[idx["Invest", :, :, :], "amorTime"] = 25
accounting_storageUnits.loc[idx["Invest", :, :, :], "interest"] = 0.06
accounting_storageUnits.loc[idx["OMFix", :, :, :], "perUnitTotal"] = 105.5 * 8 * 0.015
accounting_storageUnits.fillna(0, inplace=True)

m.list_accounting_storageUnits.append(accounting_storageUnits)
accounting_storageUnits
# %% [markdown]
# That's it. We have successfully added a lithium-ion battery as storage technology to our model. We can now run the
# script to write the *.dat files with the model definition and start a GAMS optimization run (part b).
