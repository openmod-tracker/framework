---
title: "Electric Vehicles"
lang: en-US
---

# Electric Vehicles

## General

Electric vehicles are a major driver for future electricity demand. Their electric load can be shifted in time to some degree so it is important
to explicitly model it. Usually three modes of charging and discharging are separated: Uncontrolled charging (UC), controlled charging (CC) and 
vehicle-to-grid (V2G, discharging back to the grid, thus acting as a small power plant). Types of electric vehicles that are commonly modelled in REMix are battery electric vehicles (BEVs), plug-in hybrid electric vehicles (PHEVs) and fuel cell electric vehicles (FCEVs). Additionally, different vehicle sizes have been separated, only adding to the number of vehicle type and respective profiles. For each vehicle type one set of five profiles has to be supplied. 

### Electricity from the grid to battery energy 
The connection of the fleet to the grid and thus the fleet's rated capacity varies across the day. This is provided in a profile of absolute fleet connection to the grid in GW defining the maximum electric flow from the grid to the vehicle fleet. It is a upper bound limit to the converter of controlled charging converting the commodity 'electricity' to the commodity 'EV energy stored'.
Part of the charged electricity cannot be shifted because parking times are shorter than required to charge the respective battery to it's full capacity. This part is provided to REMix in the uncontrolled charging profile in TWh per timestep representing a fixed electricity demand from the grid and a fixed inflow to the battery. Electric losses between grid and battery are accounted for so that the demand from the grid is higher than the electric feed-in to the battery. In REMix, uncontrolled charging is represented by a converter with a fixed activity profile. 
The activity of the controlled charging converter is determined in the REMix optimization subject to the constraints described above. 

### The fleet battery
The fleet battery is a model concept comprising all vehicles of a specific vehicle type. Thus, it's capacity ammounts to the the sum of all vehicle batteries of that vehicle type. Trips that follow a parking and potential plugging situation have to be possible with the battery level. This is ensured by the minimum battery level profile giving a battery level for every hour. Adversely, the battery cannot be completely filled at each time since vehicles are driving and often parking at locations without charging stations. The maximum battery level profile models the case of every vehicle of the fleet charging as soon as it connects with the full rated power until the battery is filled or the next trip is taken. These two profiles form lower and upper bound for the fleet battery level. They are given [in absolute units of TWh].  
The fleet battery has a pre-defined feed-in through uncontrolled charging and a pre-defined outflow (both optimization parameters not variables) from the battery to the respective electric motors. 

### Battery energy to driving demand
The converter from fleet battery to electric demand for driving translates the commodity 'EV stored energy' into 'electricity for driving'. It has a fixed time series, pre-defined by the electric drain profile for each timestep. This timeseries defines the amount of energy that is drained from the fleet battery in every timestep. 


## Modeling in REMix

```{figure} ../img/explanations_EVs_slide.png
:align: center
Figure: Schema of thermal power plant implementation in REMix.
```

In REMix, electric vehicles are modeled according to the following schema using the three converters, one reservoir and one sink as well as the three commodities 'electricity', 'EV stored energy' and 'electricity for driving'. The five profiles constraining the converter activities and the storage level are shown in the schema and additionally listed in the table below. 

| Profile name 				| Constrainined entity			| Constraint type 	| Unit 	|
| -------------------------	| -----------------------------	| -----------------	| ----- |
| Plugging 					| Charging station (converter)	| Upper bound 		| GW 	|
| Uncontrolled charging 	| Charging station (converter)  | Fixed       		| TWh   |
| Maximum battery energy 	| EV fleet battery (reservoir)	| Upper bound 		| TWh 	|
| Minimum battery energy 	| EV fleet battery (reservoir)	| Lower bound 		| TWh 	|
| Electric drain 			| Fixed (sink)       			| Fixed       		| TWh   |

[Profiles constraining the charging of electric vehicles. If you want to read more on how these profiles can be calculated, visit the [documentation page of VencoPy (Vehicle Energy Consumption in Python)](https://vencopy.readthedocs.io/en/latest/index.html) which we use to calculate those profiles.]

All vehicles (in a specific vehicle class such as small BEVs) are combined to one representative vehicle fleet comprising one set of sink, storage and three converters as well as five constraining profiles.

The essential parts to model electric vehicles are the modules [core_converter](https://remix.pages.gitlab.dlr.de/docs/reference/remix.model/core_converter.html), [core_storage](https://remix.pages.gitlab.dlr.de/docs/reference/remix.model/core_storage.html) and [core_sourcesink](https://remix.pages.gitlab.dlr.de/docs/reference/remix.model/core_sourcesink.html). The converters tranform the commodity electricity into stored energy and electricity for driving. Two converters (uncontrolled charging and controlled charging) model the interface between the grid and the fleet battery thus charging (controlled and uncontrolled) and discharging (controlled, via vehicle-to-grid) the fleet battery modeled as storage. The stored energy in turn is then drained from the fleet battery through a fixed profile given as a sink with a temporally resolved profile. 

Other than that, in the core_accounting module, the variable and fix costs of charging and discharging (OMfix, OMvar) and optional investments in the flexibility are accounted for.

The core_balance module balances the commodities involved in each time step.

## Data

In this part, the data that is required for modeling thermal power plants is listed and explained for the use-case of a coal power plant. Further optional features can be found in the [remix model reference](../../reference/remix.model/index.html).

### Source/Sink

In order to be able run the power plant, the fuel needs to be available. In our case, the coal can be imported from outside the modeling scope by implementing a fuel source.

**set_commodities.dat**
Example: Electricity, Coal

**set_sourcesink_techs.dat**
Example: FuelImport

**sourcesink_config.dat**

| sourcesink_config_parameter | Example |
| ------ | ------ |
| usesLowerProfile | Set to 1 to make sure that a fuel can not be sold outside of the modeling scope, since the default value for the profile will then be zero (if no profile is further specified). |
| usesUpperSum |  Set to 1 to indicate the annual amount of fuel that is availabe. The amount can be specified in sourcesink_annualSum.dat. |

**sourcesink_annualSum.dat**

| sourcesink_annualSum_parameter | Example |
| ------ | ------ |
| upper | Set to inf to indicate that an unlimited annual amount of coal is available. |

### Converter

The converter represents the thermal power plant, so in our case a coal power plant. It converts the imported coal to electricity.

**set_converter_techs.dat**
Example: Coal_PP

**set_activities.dat**
Example: Powergen (mode in which a converter produces electricity)

**converter_coefficient.dat**

| converter_coefficient_parameter | Example |
| ------ | ------ |
| coefficient | Set the coefficient for the coal in the "Powergen" mode to -2.5 and the coefficient of electricity to one to indicate an efficiency of 40%. |

**converter_capacityParam.dat**

| converter_capacity_parameter | Example |
| ------ | ------ |
| unitsLowerLimit | Set to 2 to indicate that two coal power plant units are already existing. |
| unitsUpperLimit | Set to 5 to indicate that a maximum of five coal power plants can be available in this region. This means that three units can be optimized. |

**converter_techParam.dat**

| converter_tech_parameter | Example |
| ------ | ------ |
| activityUpperLimit | Set to 0.9 to indicate an availability factor of 90% for the coal power plant. |
| lifeTime | Set to 40 to indicate a technical life time of 40 years. |

### Accounting

In the accounting module the costs of the power plant are calculated. In our case, we can also account for the carbon emission as indicator here. (Another option would be to include carbon as commodity to be able to use and/or store the emitted CO2.)

**set_indicators.dat**
Examples: CO2, CarbonCost, FuelCost, Invest, OMFix, OMVar

**accounting_sourcesinkFlow.dat**

| accounting_sourcesinkFlow_parameter | Example |
| ------ | ------ |
| perFlow | Set to 0.36 for the indicators "CO2" and "FuelImport" to indicate CO2 emissions of 0.36 kt_CO2/GWh for importing coal. Set to 0.01 for the indicators "FuelCost" and "FuelImport" to indicate coal import costs of 0.01M€/GWh. |

**accounting_converterActivity.dat**

| accounting_converterActivity_parameter | Example |
| ------ | ------ |
| perActivity | Set OMVar per activity for the coal power plant to 0.001 to indicate the cost of using the power plant, i.e. 0.001M€/GWh. |

**accounting_converterUnits.dat**

| accounting_converterUnits_parameter | Example |
| ------ | ------ |
| perUnitBuild | Set to 1500 for "Invest" indicator to specify investment costs 1500M€/GW. |
| useAnnuity | Set to one for "Invest" indicator to indicate that the cost should be calculated as annuities instead of absolute cost. |
| amorTime | Set to 40 for "Invest" indicator to use an amortization time of 40 years. |
| interest | Set to 0.05 for "Invest" indicator to indicate an interest rate of 5% for the calculation of the annuity factor. |
| perUnitTotal | Set to 60 for "OMFix" indicator to indicate OMFix costs of 60M€/GW. |

**accounting_perIndicator.dat**

| accounting_perIndicator_parameter | Example |
| ------ | ------ |
| perIndicator | Set CarbonCost for CO2 emission to 0.06 to indicate a cost of 0.06 M€/kt_CO2. Futhermore, you can link the different cost components, such as CO2 costs, fuel costs, OMVar, and OMFix, to the total system costs by setting a value of 1 for each. |

