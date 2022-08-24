---
title: "Variable Renewable Energy Sources"
lang: en-US
---

# Variable Renewable Electricity (VRE) Sources 

## VRE background

This page explains renewable energy power plants based on time-varying input, represented by converters in REMix and supply electricity. Technologies comprise photovoltaic power plants, onshore and offshore wind turbines as well as run-of-river power plants. 

Due to the heterogeneity of modeled technologies, we only give an abstract overview. For details of VRE modeling refer to [1-3]. The available renewable energy varies on seasonal and daily scales. In order to grasp this variation, (sub-)hourly timeseries are used to represent discrete historic years of this variability. Please be aware of limitations of drawing policy-relevant conclusions if not accounting for inter-annual variability [4].

## VRE modeling in REMix

![Overview on VRE modeling in REMix. Note that no sink is explicitly modeled.](../img/explanations_VRE.png)

VRE power plants are represented in REMix by converters. They are a special case because they are modeled with exactly one output commodity (electricity) and no input commodity. 
 
The variability of an energy source (e.g. wind) is represented by a normalized upper limit profile in high temporal resolution (e.g. hourly). Each value has to be in the range between 0 and 1 and represents the share of rated capacity of all installed power plants for a specific technology in a specific data node. This profile is an upper bound for the respective converter activity in each timestep. 

Power plant capacities comprise two types of capacities: Existing capacities (exogenous input to optimization) representing the available power plant park in each data node. Newly installed capacities on the other hand may be introduced to optimize the capacity of each VRE technology in each node for a specific optimization period (e.g. a year). For this optimization step, lower and upper limits for capacities can be given in order to represent political targets or potential limitations, respectively. 

Optionally a reduction factor can be given, reducing the converter activity to e.g. 80% of the rated capacity. This refers to the total installed capacity comprising previously available and newly installed capacities. Decommissioning of VRE power plants is accounted for by vintage years. 

For the cost calculation of VRE power plant expansion, additional parameters have to be given. These comprise lifetime used for vintaging, a general upper limit for the activity, specific investment per installed capacity, economic amortization time, the technology-specific interest rate and fix operation and maintenance costs.

=======

### Curtailment
How is curtailment accounted for in MISO?

## Data

### Source/Sink

In order for the power plants to produce electricity, this commodity needs to be specified as a set. 

**set_commodities.dat**
Example: Electricity


### Converter

The converter represents the VRE power plant, e.g. an onshore wind power plant. It produces electricity with a fixed given activity as an upper limit.

**set_converter_techs.dat**
Example: wind-onshore

**set_activities.dat**
Example: Powergen (mode in which a converter produces electricity)

**converter_coefficient.dat**

| converter_coefficient_parameter | Example |
| ------ | ------ |
| coefficient | Set the coefficient for the coal in the "Powergen" mode to -2.5 and the coeffient of electricity to one to indicate an efficiency of 40%. |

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




[1] Y. Scholz, 2012. Renewable energy based electricity supply at low costs : development of the REMix model and application for Europe. Dissertation. Online: https://elib.uni-stuttgart.de/bitstream/11682/2032/1/thesis_ysdruck.pdf
[2] S. Pfenninger and I. Staffell, 2016. Long-term patterns of European PV output using 30 years of validated hourly reanalysis and satellite data. Energy, 114, 1251–1265. Online: https://dx.doi.org/10.1016/j.energy.2016.08.060
[3] I. Staffell and S. Pfenninger, 2016. Using Bias-Corrected Reanalysis to Simulate Current and Future Wind Power Output. Energy, 114, 1224–1239. Online: https://dx.doi.org/10.1016/j.energy.2016.08.068
[4] S. Collins, P. Deane, B. Ó Gallachóir, S. Pfenninger, I. Staffell. 2018. Impacts of Inter-annual Wind and Solar Variations on the European Power System. Joule, 2(10), 2076-2090. Online: https://doi.org/10.1016/j.joule.2018.06.020