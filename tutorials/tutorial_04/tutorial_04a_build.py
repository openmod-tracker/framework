# %% [markdown]
# # Tutorial 4 - part a: setting up the model
#
# In this tutorial we have a closer look at **electric vehicles**. In the first tutorial we had renewable energies in
# the system and checked two weeks with the highest and lowest renewable generation. The feed-in from renewable
# energies was mainly limited by the feed-in time series. As a next step, in this tutorial we include technologies to
# store the electrical energy from the volatile renewable sources and thus add a flexibility.
#
# As mentioned during tutorial_01, we will use it as a base model here by simply importing the REMixStructure object
# `m` filled from that tutorial and adding a storage technology to it.

# %% [markdown]
# ## Setting up Python
#
# In this first section, we are importing the Python packages needed to run the model and later exemplary evaluation.
# There are also directories defined where the model data and optimization results will later be stored.
#
# For the purpose of the tutorials, we have prepared some dummy data with time profiles that will also be loaded here.

# %%
# importing dependencies
import sys
import pathlib
import pandas as pd
import numpy as np

# %%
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

# define often-used shortcut
idx = pd.IndexSlice
# %%
# Storage Unit
# Battery Max = SoC upper bound
# Battery Min = SoC lower bound

# Converters
# Charging Availability = Maximum Charging Capacity (upper bound) in % of total fleet
# -> need a parameter accounting for number of cars per region

# Sources-Sinks
# Driving Power = electricity consumption of EVs

# Uncontrolled Charging
# Explain it is simply modelled as an additional inflexible demand

# EV Storage Converter (Charging Infrastucture - Energy System) for Controlled Charging (CC)

# Power:
# uncontrolled charging  = values for an average vehicle - unit: kW/vehicle (-> need vehicle number per node)
# drivePower = values for an average vehicle - unit: kW/vehicle (-> need vehicle number per node)
# maxChargeAvail = average maximum hourly recharge capacity of the EV fleet - unit: kW/vehicle
# (given in fleet percentage -> need vehicle number per node)

# Energy:
# State profiles (SoC mon and SoC max) = time series containing the minimum energy level of the vehicle batteries.
# Profiles can be either in energy units [kWh] or relative to the battery capacity.
# Activity profile in miso are percentages [0:1] of maximum converter capacity
# Coefficient profile (dynamic coefficients)
# Approach: converter vehicle base into capacity base
# (potentially include this transformation into VencoPy), remove vehicle side from miso, rather a vencopy thing

# timeseries profiles are normalized, need additional inputs related to EV annual demand to scale and
# share of controlled charging (CC) & uncontrolled charging (UC)

# Annual electricity demand of the overall car park of the corresponding vehicle technology and region [TWh/a]
ev_annual_demand = {
    "CH_data": 4.4753,
    "DE_data": 5.5913,
    "FR_data": 0.8451,
    "IT_data": 2.4732,
}

# vehicles/node (ideally differs per model year)
vehicle_number = {
    "CH_data": 1714.436,
    "DE_data": 2141.963,
    "FR_data": 323.748,
    "IT_data": 947.455,
}

# AvailabilityVehicleToGrid = Share of electric cars equipped with uni or bi-directional charging control [%/100].
# Note that all cars without uni- or bi-directional charging control are charged according to the uncontrolled profile.
smartcharging_share = {"CH_data": 0.8, "DE_data": 0.8, "FR_data": 0.8, "IT_data": 0.8}

ev_uncontrolled_vehicle_number = {
    key: round(value * (1 - smartcharging_share[key]), 4)
    for key, value in vehicle_number.items()
}
ev_controlled_vehicle_number = {
    key: round(value * (smartcharging_share[key]), 4)
    for key, value in vehicle_number.items()
}
# %%
# number of vehicles per model node -> used to calculate the converter upper limit from timeseries & vehicles
ev_parameters = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["CH_data", "DE_data", "FR_data", "IT_data"], m.list_yearsToCalc, ["EVs_UC", "EVs_CC"]]
    )
)
# vehicles/node (ideally differs per model year)
ev_parameters.loc[
    idx["CH_data", :, "EVs_UC"], "EVs_Number"
] = ev_uncontrolled_vehicle_number["CH_data"]
ev_parameters.loc[
    idx["DE_data", :, "EVs_UC"], "EVs_Number"
] = ev_uncontrolled_vehicle_number["DE_data"]
ev_parameters.loc[
    idx["FR_data", :, "EVs_UC"], "EVs_Number"
] = ev_uncontrolled_vehicle_number["FR_data"]
ev_parameters.loc[
    idx["IT_data", :, "EVs_UC"], "EVs_Number"
] = ev_uncontrolled_vehicle_number["IT_data"]

# vehicles/node (ideally differs per model year)
ev_parameters.loc[
    idx["CH_data", :, "EVs_CC"], "EVs_Number"
] = ev_controlled_vehicle_number["CH_data"]
ev_parameters.loc[
    idx["DE_data", :, "EVs_CC"], "EVs_Number"
] = ev_controlled_vehicle_number["DE_data"]
ev_parameters.loc[
    idx["FR_data", :, "EVs_CC"], "EVs_Number"
] = ev_controlled_vehicle_number["FR_data"]
ev_parameters.loc[
    idx["IT_data", :, "EVs_CC"], "EVs_Number"
] = ev_controlled_vehicle_number["IT_data"]

ev_parameters.index.names = ["region", "year", "tech"]
ev_parameters
# %%
# define CC (controlled charging) converter
# technology parameters
converter_techParam = pd.DataFrame(
    index=pd.MultiIndex.from_product([["EVs_CC"], m.list_yearsToCalc])
)
converter_techParam.loc[idx[["EVs_CC"], :], "lifeTime"] = 15
converter_techParam.loc[idx[["EVs_CC"], :], "activityUpperLimit"] = 1

m.list_converter_techParam.append(converter_techParam)
converter_techParam
# converter from energy system to the storage
converter_coefficient = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["EVs_CC"], m.list_yearsToCalc, ["Charge", "Discharge"], ["Elec", "EV_Stored"]]
    )
)
converter_coefficient.loc[idx["EVs_CC", :, "Charge", "Elec"], "coefficient"] = -1
converter_coefficient.loc[idx["EVs_CC", :, "Charge", "EV_Stored"], "coefficient"] = 0.99
converter_coefficient.loc[idx["EVs_CC", :, "Discharge", "Elec"], "coefficient"] = 1
converter_coefficient.loc[
    idx["EVs_CC", :, "Discharge", "EV_Stored"], "coefficient"
] = -0.99

converter_coefficient.dropna(how="all", inplace=True)
m.list_converter_coefficient.append(converter_coefficient)
converter_coefficient
# %%
accounting_converterUnits = pd.DataFrame(
    index=pd.MultiIndex.from_product([["Invest", "OMFix"], ["global"], ["EVs_CC"], m.list_yearsToCalc])
).sort_index()
accounting_converterUnits.loc[
    idx["Invest", :, "EVs_CC", :], "perUnitBuild"
] = 0.0  # Mio EUR / unit
accounting_converterUnits.loc[idx["Invest", :, "EVs_CC", :], "useAnnuity"] = 1
accounting_converterUnits.loc[idx["Invest", :, "EVs_CC", :], "amorTime"] = 30
accounting_converterUnits.loc[idx["Invest", :, "EVs_CC", :], "interest"] = 0.06
accounting_converterUnits.loc[idx["OMFix", :, "EVs_CC", :], "perUnitTotal"] = 16.0
accounting_converterUnits.fillna(0, inplace=True)

m.list_accounting_converterUnits.append(accounting_converterUnits)
accounting_converterUnits
# %%
# Adding operational costs for the activities of the converter
# (charging infrastructure activities towards energy system)
accounting_converterActivity = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["OMVar"], ["global"], ["EVs_CC"], m.list_yearsToCalc, ["Charge", "Discharge"]]
    )
)
accounting_converterActivity["perActivity"] = 0
# Add values (KEur/MWh)
accounting_converterActivity.loc[
    idx["OMVar", :, "EVs_CC", :, "Charge"], "perActivity"
] = 0.001
accounting_converterActivity.loc[
    idx["OMVar", :, "EVs_CC", :, "Discharge"], "perActivity"
] = 0.001

m.list_accounting_converterActivity.append(accounting_converterActivity)
accounting_converterActivity
# %%
# read-in timeseries converters (region, tech, year, type, profile)
# .set_index("cet_cest_timestamp")
charging_avail = pd.read_csv("../_input/vencopy_profiles/vencopy_ChargeAvail_2050.csv")

charging_avail.rename(
    columns={"Unnamed: 0": "tech", "Unnamed: 1": "timestamp"}, inplace=True
)
charging_avail["type"] = "upper"
charging_avail["year"] = 2030
charging_avail["tech"] = charging_avail["tech"].str.replace("BEV", "EVs_CC")
charging_avail = charging_avail[
    [
        "DE_BadenWue",
        "DE_Bayern",
        "DE_Hessen",
        "DE_Thueringen",
        "type",
        "year",
        "tech",
        "timestamp",
    ]
]
charging_avail.rename(
    columns={
        "DE_BadenWue": "CH_data",
        "DE_Bayern": "DE_data",
        "DE_Thueringen": "FR_data",
        "DE_Hessen": "IT_data",
    },
    inplace=True,
)
charging_avail = charging_avail[charging_avail["tech"] == "EVs_CC"]
charging_avail = charging_avail.melt(id_vars=["tech", "timestamp", "year", "type"])
charging_avail.rename(
    columns={"value": "chargingAvailabililty", "variable": "region"}, inplace=True
)
charging_avail = charging_avail.set_index(
    ["region", "tech", "year", "type", "timestamp"]
).unstack(4)
charging_avail.columns = charging_avail.columns.droplevel(0)

charging_avail
# %%
charging_numpy = charging_avail.to_numpy()
ev_parameters_numpy = ev_parameters.loc[:, :, "EVs_CC"].to_numpy()

charging_avail_numpy = charging_numpy * ev_parameters_numpy
charging_avail_scaled = pd.DataFrame(
    charging_avail_numpy, columns=charging_avail.columns, index=charging_avail.index
)

charging_avail_scaled_stack = pd.DataFrame(charging_avail_scaled.stack())
max_capacity = charging_avail_scaled_stack.groupby(["region", "year", "tech"]).agg(max)
max_capacity = max_capacity.rename(columns={0: "unitsUpperLimit"})
max_capacity = max_capacity / 1000
max_capacity
# %%
# set maximum charging capacity based on vehicle number
converter_capacityParam = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.list_nodesData, m.list_yearsToCalc, ["EVs_CC"]]
    )
)
converter_capacityParam.index.names = ["region", "year", "tech"]
converter_capacityParam["unitsUpperLimit"] = max_capacity["unitsUpperLimit"]
converter_capacityParam["unitsLowerLimit"] = max_capacity["unitsUpperLimit"]

m.list_converter_capacityParam.append(converter_capacityParam)
converter_capacityParam
# %%
# scale timeseries
charging_avail_scaled_numpy = charging_avail_scaled.to_numpy()
max_capacity_numpy = max_capacity.to_numpy()

charging_avail_scaled_numpy = charging_avail_scaled_numpy / max_capacity_numpy
converter_activityProfile = pd.DataFrame(
    charging_avail_scaled_numpy,
    columns=charging_avail_scaled.columns,
    index=charging_avail_scaled.index,
)
converter_activityProfile = converter_activityProfile / 1000
converter_activityProfile = converter_activityProfile.swaplevel(i=1, j=2, axis=0)

m.list_converter_activityProfile.append(converter_activityProfile)
converter_activityProfile
# %%
# EV Storage Reservoir
# technology parameters
storage_techParam = pd.DataFrame(
    index=pd.MultiIndex.from_product([["EV_Storage"], m.list_yearsToCalc])
)
storage_techParam.loc[idx["EV_Storage", :], "lifeTime"] = 15
storage_techParam.loc[
    idx["EV_Storage", :], "levelUpperLimit"
] = 1  # does not come into play
storage_techParam.loc[
    idx[["EV_Storage"], :], "levelLowerLimit"
] = 0  # does not come into play

m.list_storage_techParam.append(storage_techParam)
storage_techParam
# %%
# Annual capacity of EV fleet per node taken from Optimo (timeseries are a percentage of fleet)
# BW 4.473 TWh annual = 4473 GWh annual = 16102800 GJ (/8760*60*60) = 0.5106164383561644 GW
# BY 5.59 TWh annual = 5590 GWh annual = 20124000 GJ = 0.6381278538812786 GW
# HE 2.47 TWh annual = 2470 GWh annual = 8892000 GJ = 0.2819634703196347 GW
# TH 0.8451 TWh annual = 845.1 GWh annual = 3042360 GJ = 0.09647260273972602 GW

storage_reservoirParam = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.list_nodesData, m.list_yearsToCalc, ["EV_Storage"]]
    )
)
# GWh_el maximum fleet capacity
storage_reservoirParam.loc[idx["CH_data", :, "EV_Storage"], "unitsUpperLimit"] = (
    4473 / 1000
)
storage_reservoirParam.loc[idx["DE_data", :, "EV_Storage"], "unitsUpperLimit"] = (
    5590 / 1000
)
# GWh_el maximum fleet capacity
storage_reservoirParam.loc[idx["FR_data", :, "EV_Storage"], "unitsUpperLimit"] = (
    2470 / 1000
)
storage_reservoirParam.loc[idx["IT_data", :, "EV_Storage"], "unitsUpperLimit"] = (
    845.1 / 1000
)

storage_reservoirParam.loc[idx[:, :, "EV_Storage"], "unitsLowerLimit"] = 0

m.list_storage_reservoirParam.append(storage_reservoirParam)
storage_reservoirParam
# %%
storage_sizeParam = pd.DataFrame(
    index=pd.MultiIndex.from_product([["EV_Storage"], m.list_yearsToCalc, ["EV_Stored"]])
)
# GWh_ch (maximum capacity model can use if 1 * unitsUpperLimit see above)
storage_sizeParam.loc[idx["EV_Storage", :, "EV_Stored"], "size"] = 1
storage_sizeParam = storage_sizeParam.dropna()

m.list_storage_sizeParam.append(storage_sizeParam)
storage_sizeParam
# %%
accounting_storageUnits = pd.DataFrame(
    index=pd.MultiIndex.from_product([["Invest", "OMFix"], ["global"], ["EV_Storage"], m.list_yearsToCalc])
)
# Since our storage unit can store 1 GWh we need to scale the Mio  EUR / GWh value with 8
accounting_storageUnits.loc[idx["Invest", :, :, :], "perUnitBuild"] = 0 * 1
accounting_storageUnits.loc[idx["Invest", :, :, :], "useAnnuity"] = 1
accounting_storageUnits.loc[idx["Invest", :, :, :], "amorTime"] = 15
accounting_storageUnits.loc[idx["Invest", :, :, :], "interest"] = 0.06
accounting_storageUnits.loc[idx["OMFix", :, :, :], "perUnitTotal"] = 0 * 1 * 0.015
accounting_storageUnits = accounting_storageUnits.dropna(how="all").fillna(0)

m.list_accounting_storageUnits.append(accounting_storageUnits)
accounting_storageUnits
# %%
# Adding EV Storage (SoC) Timeseries
# EV Flexible Load
# The flexible load time series describes the fraction of the capacity that can be shifted at the given time,
# it is associated with the converter component of EV storage.

# read-in timeseries for storage upper and lower bound
SoCMin = pd.read_csv("../_input/vencopy_profiles/vencopy_BatMin_2050.csv")

SoCMin.rename(columns={"Unnamed: 0": "tech", "Unnamed: 1": "timestamp"}, inplace=True)
SoCMin["type"] = "lower"
SoCMin["years"] = 2030
SoCMin["tech"] = SoCMin["tech"].str.replace("BEV", "EV_Storage")
SoCMin = SoCMin[
    [
        "DE_BadenWue",
        "DE_Bayern",
        "DE_Hessen",
        "DE_Thueringen",
        "type",
        "years",
        "tech",
        "timestamp",
    ]
]
SoCMin.rename(
    columns={
        "DE_BadenWue": "CH_data",
        "DE_Bayern": "DE_data",
        "DE_Thueringen": "FR_data",
        "DE_Hessen": "IT_data",
    },
    inplace=True,
)
SoCMin = SoCMin[SoCMin["tech"] == "EV_Storage"]
SoCMin = SoCMin.melt(id_vars=["tech", "timestamp", "years", "type"])
SoCMin.rename(columns={"value": "SoCMin", "variable": "region"}, inplace=True)
SoCMin = SoCMin.set_index(["region", "years", "tech", "type", "timestamp"]).unstack(4)
SoCMin.columns = SoCMin.columns.droplevel(0)

SoCMax = pd.read_csv("../_input/vencopy_profiles/vencopy_BatMax_2050.csv")
SoCMax.rename(columns={"Unnamed: 0": "tech", "Unnamed: 1": "timestamp"}, inplace=True)
SoCMax["type"] = "upper"
SoCMax["years"] = 2030
SoCMax["tech"] = SoCMax["tech"].str.replace("BEV", "EV_Storage")
SoCMax = SoCMax[
    [
        "DE_BadenWue",
        "DE_Bayern",
        "DE_Hessen",
        "DE_Thueringen",
        "type",
        "years",
        "tech",
        "timestamp",
    ]
]
SoCMax.rename(
    columns={
        "DE_BadenWue": "CH_data",
        "DE_Bayern": "DE_data",
        "DE_Thueringen": "FR_data",
        "DE_Hessen": "IT_data",
    },
    inplace=True,
)
SoCMax = SoCMax[SoCMax["tech"] == "EV_Storage"]
SoCMax = SoCMax.melt(id_vars=["tech", "timestamp", "years", "type"])
SoCMax.rename(columns={"value": "SoCMax", "variable": "region"}, inplace=True)
SoCMax = SoCMax.set_index(["region", "years", "tech", "type", "timestamp"]).unstack(4)
SoCMax.columns = SoCMax.columns.droplevel(0)
# %%
SoCMin_numpy = SoCMin.to_numpy()
vehicle_number_numpy = np.array(list(vehicle_number.values())).reshape(4, 1)

SoCMin_scaled_numpy = SoCMin_numpy * vehicle_number_numpy
SoCMin_scaled = pd.DataFrame(
    SoCMin_scaled_numpy, columns=SoCMin.columns, index=SoCMin.index
)
SoCMin_scaled_stack = pd.DataFrame(SoCMin_scaled.stack())

SoCMax_numpy = SoCMax.to_numpy()
SoCMax_scaled_numpy = SoCMax_numpy * vehicle_number_numpy
SoCMax_scaled = pd.DataFrame(
    SoCMax_scaled_numpy, columns=SoCMax.columns, index=SoCMax.index
)
SoCMax_scaled_stack = pd.DataFrame(SoCMax_scaled.stack())
max_SoCMax_scaled = SoCMax_scaled_stack.groupby(["region", "years", "tech"]).agg(max)
max_SoCMax_scaled = max_SoCMax_scaled.rename(columns={0: "unitsUpperLimit"})
max_SoCMax_scaled = max_SoCMax_scaled / 1000

SoCMin_scaled
# %%
# scale timeseries
SoCMin_scaled_numpy = SoCMin_scaled.to_numpy()
SoCMax_scaled_numpy = SoCMax_scaled.to_numpy()

max_SoCMax_scaled_numpy = max_SoCMax_scaled.to_numpy()

SoCMax_scaled_numpy = SoCMax_scaled_numpy / max_SoCMax_scaled_numpy
SoCMin_scaled_numpy = SoCMin_scaled_numpy / max_SoCMax_scaled_numpy

SoCMin_minmax = pd.DataFrame(
    SoCMin_scaled_numpy, columns=SoCMin.columns, index=SoCMin.index
)
SoCMax_minmax = pd.DataFrame(
    SoCMax_scaled_numpy, columns=SoCMax.columns, index=SoCMax.index
)

SoCMin_minmax = SoCMin_minmax / 1000
SoCMax_minmax = SoCMax_minmax / 1000
SoCMin_minmax = SoCMin_minmax.swaplevel(1, 2)
SoCMax_minmax = SoCMax_minmax.swaplevel(1, 2)

# FIXME: storage list missing
m.list_storage_levelProfile.append(SoCMin_minmax)
m.list_storage_levelProfile.append(SoCMax_minmax)

SoCMin_minmax
# %%
# Adding EV Demand for Driving
# Power needed for propulsion
# Fixed demand for propulsion -> sink supplied by new commodity (electricity for driving)
# Converter for driving -> converter (car)
# [x] Define converter
# [x] Define activity for conv
# [ ] Define indicator for conv
# [x] Define indicator for act
# Defining a converter, which converts EV stored electricity into electricity for driving (actual demand - fixed)
converter_coefficientProfile = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["EVs"], m.list_yearsToCalc, ["Discharge_Driving"], ["EV_Stored", "driving_energy"]]
    )
)
converter_coefficientProfile.loc[
    idx["EVs", :, "Discharge_Driving", "EV_Stored"], "coefficient"
] = -1.05  # EV_storage to EVs
converter_coefficientProfile.loc[
    idx["EVs", :, "Discharge_Driving", "driving_energy"], "coefficient"
] = 1  # Actual Demand for driving

converter_coefficientProfile.dropna(how="all", inplace=True)

m.list_converter_coefficient.append(
    converter_coefficientProfile
)  # FIXME: list_converter_coefficient ??
converter_coefficientProfile
# %%
# converter for driving
converter_techParam = pd.DataFrame(index=pd.MultiIndex.from_product([["EVs"], m.list_yearsToCalc]))
converter_techParam.loc[idx[["EVs"], :], "lifeTime"] = 15
converter_techParam.loc[idx[["EVs"], :], "activityUpperLimit"] = 1

m.list_converter_techParam.append(converter_techParam)
converter_techParam
# %%
# read in timeseries demand driving (region, tech, year, type, profile)
# .set_index("cet_cest_timestamp")
demand_driving = pd.read_csv("../_input/vencopy_profiles/vencopy_DrivPower_2050.csv")

demand_driving.rename(
    columns={"Unnamed: 0": "tech", "Unnamed: 1": "timestamp"}, inplace=True
)
demand_driving["type"] = "fixed"
demand_driving["years"] = 2030
demand_driving["commodity"] = "driving_energy"
demand_driving["tech"] = demand_driving["tech"].str.replace("BEV", "DemandEV")
demand_driving = demand_driving[
    [
        "DE_BadenWue",
        "DE_Bayern",
        "DE_Hessen",
        "DE_Thueringen",
        "type",
        "years",
        "tech",
        "timestamp",
        "commodity",
    ]
]
demand_driving = demand_driving[demand_driving["tech"] == "DemandEV"]
demand_driving.rename(
    columns={
        "DE_BadenWue": "CH_data",
        "DE_Bayern": "DE_data",
        "DE_Thueringen": "FR_data",
        "DE_Hessen": "IT_data",
    },
    inplace=True,
)
demand_driving = demand_driving.melt(
    id_vars=["tech", "timestamp", "years", "type", "commodity"]
)
demand_driving.rename(
    columns={"value": "driving_energy", "variable": "region"}, inplace=True
)
demand_driving = demand_driving.set_index(
    ["region", "years", "tech", "commodity", "type", "timestamp"]
).unstack(5)
demand_driving.columns = demand_driving.columns.droplevel(0)

demand_driving

demand_driving_numpy = demand_driving.to_numpy()
vehicle_number_numpy = np.array(list(vehicle_number.values())).reshape(4, 1)

demand_driving_scaled_numpy = -(demand_driving_numpy * vehicle_number_numpy)
demand_driving_scaled = pd.DataFrame(
    demand_driving_scaled_numpy,
    columns=demand_driving.columns,
    index=demand_driving.index,
)
sourcesink_timeSeries = demand_driving_scaled / 1000

m.list_sourcesink_timeSeries.append(sourcesink_timeSeries)
sourcesink_timeSeries
# %%
# demand configuration (sets fixed profile for demand for propulsion)
idx_array = [
    list(set(demand_driving.index.get_level_values(i)))
    for i in range(len(demand_driving.index.levels) - 1)
]
df_driving_demand_cfg = pd.DataFrame(index=pd.MultiIndex.from_product(idx_array))
df_driving_demand_cfg.loc[idx[:, :, :, :], "usesFixedProfile"] = 1

m.list_sourcesink_config.append(df_driving_demand_cfg)
df_driving_demand_cfg
# %%
max_capacity = pd.DataFrame({"unitsUpperLimit": -demand_driving_scaled.T.min()})
max_capacity = max_capacity.droplevel(-1).droplevel(-1)
max_capacity.index.names = ["region", "year", "tech"]

max_capacity
# %%
# "converter_capacityParam.dat"
# set max charging capacity based on vehicle number
converter_capacityParam = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.list_nodesData, m.list_yearsToCalc, ["EVs"]]
    )
)
converter_capacityParam.index.names = ["region", "year", "tech"]
converter_capacityParam["unitsUpperLimit"] = max_capacity["unitsUpperLimit"].values
converter_capacityParam["unitsLowerLimit"] = max_capacity["unitsUpperLimit"].values

m.list_converter_capacityParam.append(converter_capacityParam)
converter_capacityParam
# %%
# EV Storage Converter (Charging Infrastucture - Energy System) for uncontrolled charging (UC)
# read-in timeseries converters (region, tech, year, type, profile)
# .set_index("cet_cest_timestamp")
charging_avail_uc = pd.read_csv(
    "../_input/vencopy_profiles/vencopy_UncontrCharge_2050.csv"
)

charging_avail_uc.rename(
    columns={"Unnamed: 0": "tech", "Unnamed: 1": "timestamp"}, inplace=True
)
charging_avail_uc["type"] = "fixed"
charging_avail_uc["years"] = 2030
charging_avail_uc["tech"] = charging_avail_uc["tech"].str.replace("BEV", "EVs_UC")
charging_avail_uc = charging_avail_uc[charging_avail_uc["tech"] == "EVs_UC"]
charging_avail_uc = charging_avail_uc[
    [
        "DE_BadenWue",
        "DE_Bayern",
        "DE_Hessen",
        "DE_Thueringen",
        "type",
        "years",
        "tech",
        "timestamp",
    ]
]
charging_avail_uc.rename(
    columns={
        "DE_BadenWue": "CH_data",
        "DE_Bayern": "DE_data",
        "DE_Thueringen": "FR_data",
        "DE_Hessen": "IT_data",
    },
    inplace=True,
)
charging_avail_uc = charging_avail_uc.melt(
    id_vars=["tech", "timestamp", "years", "type"]
)
charging_avail_uc.rename(
    columns={"value": "chargingAvailabililty", "variable": "region"}, inplace=True
)
charging_avail_uc = charging_avail_uc.set_index(
    ["region", "years", "tech", "type", "timestamp"]
).unstack(4)
charging_avail_uc.columns = charging_avail_uc.columns.droplevel(0)

m.list_converter_activityProfile.append(charging_avail_uc)
charging_avail_uc
# %%
# rescale normalized timeseries by number of vehicles
charging_uc_numpy = charging_avail_uc.to_numpy()
ev_parameters_numpy = ev_parameters.loc[:, :, "EVs_UC"].to_numpy()

charging_avail_uc_numpy = charging_uc_numpy * ev_parameters_numpy
charging_avail_uc_scaled = pd.DataFrame(
    charging_avail_uc_numpy,
    columns=charging_avail_uc.columns,
    index=charging_avail_uc.index,
)
charging_avail_uc_scaled_stack = pd.DataFrame(charging_avail_uc_scaled.stack())
max_capacity_uc = charging_avail_uc_scaled_stack.groupby(
    ["region", "years", "tech"]
).agg(max)
max_capacity_uc = max_capacity_uc.rename(columns={0: "unitsUpperLimit"})

max_capacity_uc
# %%
# "converter_capacityParam.dat"
# set max charging capacity based on vehicle number
converter_capacityParam = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [m.list_nodesData, m.list_yearsToCalc, ["EVs_UC"]]
    )
)
converter_capacityParam.index.names = ["region", "years", "tech"]
converter_capacityParam["unitsUpperLimit"] = max_capacity_uc["unitsUpperLimit"]
converter_capacityParam["unitsLowerLimit"] = max_capacity_uc["unitsUpperLimit"]
converter_capacityParam = converter_capacityParam / 1000

m.list_converter_capacityParam.append(converter_capacityParam)
converter_capacityParam
# %%
# scale timeseries
charging_avail_uc_scaled_numpy = charging_avail_uc_scaled.to_numpy()
max_capacity_uc_numpy = max_capacity_uc.to_numpy()

charging_avail_uc_scaled_numpy = charging_avail_uc_scaled_numpy / max_capacity_uc_numpy
charging_avail_uc_minmax = pd.DataFrame(
    charging_avail_uc_scaled_numpy,
    columns=charging_avail_uc_scaled.columns,
    index=charging_avail_uc_scaled.index,
)

m.list_converter_activityProfile.append(charging_avail_uc_minmax)
charging_avail_uc_minmax
# %%
# "converter_techParam.dat"
# define UC (uncontrolled charging) converter
# technology parameters
converter_techParam = pd.DataFrame(
    index=pd.MultiIndex.from_product([["EVs_UC"], m.list_yearsToCalc])
)
converter_techParam.loc[idx[["EVs_UC"], :], "lifeTime"] = 15
converter_techParam.loc[idx[["EVs_UC"], :], "activityUpperLimit"] = 1

m.list_converter_techParam.append(converter_techParam)
converter_techParam
# %%
# "converter_coefficient.dat"
# converter from energy system to the storage
converter_coefficient = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["EVs_UC"], m.list_yearsToCalc, ["Charge"], ["Elec", "EV_Stored"]]
    )
)
converter_coefficient.loc[idx["EVs_UC", :, "Charge", "Elec"], "coefficient"] = -1
converter_coefficient.loc[
    idx["EVs_UC", :, "Charge", "EV_Stored"], "coefficient"
] = 0.95  # eff from grid to battery (eff charging station)
converter_coefficient.dropna(how="all", inplace=True)

m.list_converter_coefficient.append(converter_coefficient)
converter_coefficient
# %%
accounting_converterUnits = pd.DataFrame(
    index=pd.MultiIndex.from_product([["Invest", "OMFix"], ["global"], ["EVs_UC"], m.list_yearsToCalc])
).sort_index()
accounting_converterUnits.loc[
    idx["Invest", :, "EVs_UC", :], "perUnitBuild"
] = 0.0  # Mio EUR / unit
accounting_converterUnits.loc[idx["Invest", :, "EVs_UC", :], "useAnnuity"] = 1
accounting_converterUnits.loc[idx["Invest", :, "EVs_UC", :], "amorTime"] = 30
accounting_converterUnits.loc[idx["Invest", :, "EVs_UC", :], "interest"] = 0.06
accounting_converterUnits.loc[idx["OMFix", :, "EVs_UC", :], "perUnitTotal"] = 16.0
accounting_converterUnits.fillna(0, inplace=True)

m.list_accounting_converterUnits.append(accounting_converterUnits)
accounting_converterUnits
# %%
# "accounting_converterActivity.dat"
# Adding operational costs for the activities of the converter (charging infrastructure activities towards energy
# system)
accounting_converterActivity = pd.DataFrame(
    index=pd.MultiIndex.from_product(
        [["OMVar"], ["global"], ["EVs_UC"], m.list_yearsToCalc, ["Charge", "Discharge"]]
    )
)
accounting_converterActivity["perActivity"] = 0

# add values
accounting_converterActivity.loc[
    idx["OMVar", :, "EVs_UC", :, "Charge"], "perActivity"
] = 0.001  # kEur/MWh
accounting_converterActivity.loc[
    idx["OMVar", :, "EVs_UC", :, "Discharge"], "perActivity"
] = 0.001  # kEur/MWh

m.list_accounting_converterActivity.append(accounting_converterActivity)
accounting_converterActivity
# %% [markdown]
#
# That's it. We have successfully added electric vehicles to our model, specifying a share of the fleet whose charging
# can be controlled (in contrast to uncontrolled charging). We can now move to part b of the tutorial and run the
# optimization.
