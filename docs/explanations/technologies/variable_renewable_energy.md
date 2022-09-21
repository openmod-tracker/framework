---
title: "Variable Renewable Energy Sources"
lang: en-US
---

# Variable Renewable Electricity (VRE) Sources 

## VRE background

This page explains renewable energy power plants based on time-varying input, represented by converters in REMix which supply electricity. Technologies comprise photovoltaic power plants, onshore and offshore wind turbines as well as run-of-river power plants. 

Due to the heterogeneity of modeled technologies, we only give an abstract overview. For details of VRE modeling refer to [1-3]. The available renewable energy varies on seasonal and daily scales. In order to grasp this variation, (sub-)hourly timeseries are used to represent discrete historic years of this variability. Please be aware of limitations of drawing policy-relevant conclusions if not accounting for inter-annual variability [4].

## VRE modeling in REMix

![Overview on VRE modeling in REMix.](../../img/REMix_figures_VRE.png)

VRE power plants are represented in REMix by converters. They are a special case because they can be modeled with exactly one output commodity (electricity) and no input commodity. 
 
The variability of an energy source (e.g. wind) is represented by a normalized profile in high temporal resolution (e.g. hourly). Each value has to be in the range between 0 and 1 and represents the share of rated capacity of all installed power plants for a specific technology in a specific data node. This profile represents the respective potential of each renewable energy technology in each timestep. 

Power plant capacities comprise two types of capacities: Existing capacities (exogenous input to optimization) representing the available power plant park in each data node (represented by lower limits). Newly installable capacities on the other hand may be introduced to optimize the capacity of each VRE technology in each node for a specific optimization period (e.g. a year). For this optimization step, lower and upper limits for capacities can be given in order to represent political targets or potential limitations, respectively. 

Optionally, a reduction factor can be given, reducing the converter activity to e.g. 80% of the rated capacity. This refers to the total installed capacity comprising previously available and newly installed capacities. Decommissioning of VRE power plants is accounted for by vintage years. 

For the cost calculation of VRE power plant expansion, additional parameters have to be given. These comprise lifetime used for vintaging, specific investment per installed capacity, economic amortization time, the technology-specific interest rate and fix operation and maintenance costs.


### Curtailment

Curtailment can be considered in REMix by including a fixed activity profile for the converter technologies instead of an upper limit. Each technology has two activities asigned, one that produces electricity and one that represents curtailment. REMix can then decide which share of the activity profile potential is used to generate electricity and which part is curtailed.

## Data

The variability of wind and PV energy sources can be modeled in REMix as a combination of [source](../../reference/remix.model/core_sourcesink.html), [converter](../../reference/remix.model/core_converter.html) and [commodity](../../reference/remix.model/sets.html#commodity).

### Source/Sink

In order for the power plants to produce electricity, this commodity needs to be specified as a set. Also a commodity can be defined that represents the curtailed electricity: 

**set_commodities.dat**
Example: Electricity, Electricity_curtailed


### Converter

The converter represents the VRE power plant, e.g. an onshore wind power plant. It produces electricity with an activity profile given. First, the converter has to defined in the file *set_converter_techs.dat*.

#### Sets 

**set_converter_techs.dat**
Example: Wind_onshore

Secondly, activities have to be specified in the file *set_activities.dat*.

**set_activities.dat**
Example: Powergen (mode in which a converter produces electricity), Curtailment (mode in which the electricity is curtailed)

#### Parameters

The coefficient parameter has two functions. It maps a converter technology to an activity, a year and a commodity, e.g. the *converter* Wind_onshore produces the *commodity* Electricity in the *year* 2050 via the *activity* Powergen. Secondly, it defines if the specified commodity is consumed (value < 0) or produced (value > 0) and at how much of the commodity per unit of activity. In our example of an onshore wind turbine, the activity coefficient can be set to 1, since the potential of the power plants is already repesented with the activity profile (there are alternative ways of modeling, e.g. using a *commodity* wind energy and a coefficient profile. That will not be discussed here).

**converter_coefficient.dat**

| converter_coefficient_parameter | Example value | Explanation |
| ------ | ------ | ------ |
| coefficient | 1 | Set the coefficient for Wind_onshore for Electricity in the "Powergen" mode to 1 and the coeffient for Electricity_curtailed in the "Curtailment" mode to 1. Temporal profiles will be specified elsewhere. |

**converter_capacityParam.dat**

The capacity parameter specifies the boundaries for the converter capacity expansion. The following sets have to be given:

- nodesModel: Every node with the given *converter* should be specified
- years:  Each year for which the *converter* capacity should be optimized
- converter_techs: Set name of the *converter* technology

| converter_capacity_parameter | Example value | Explanation |
| ------ | ------ | ------ |
| unitsLowerLimit | 0 | Set to 0 to indicate that a minimum of zero onshore wind turbine units can be available in this region. This means that no previously built capacities are available. |
| unitsUpperLimit | 5 | Set to 5 to indicate that a maximum of five onshore wind turbine units can be available in this region. |

In order to exogenously give a fixed park of VRE capacities set unitsLowerLimit exactly to unitsUpperLimit.

**converter_activityProfile.dat**

- nodesModel: Every node with the given *converter* should be specified
- converter_techs: Set name of the *converter* technology
- years:  Each year for which the *converter* capacity should be optimized
- profileType: Must be one of 'lower', 'upper' and 'fixed'.

| converter_activityProfile | Recommended value | Explanation |
| ------ | ------ | ------ |
| t0001 | Value between 0 and 1 | Value of the normalized profile for generating electricity from the converter technology in time step 1. |
| t0002 | Value between 0 and 1 | Value of the normalized profile for generating electricity from the converter technology in time step 2. |
| ... | ... | ... |

						  t0001	 t0002	...
	Albania . HydroRunOfRiver . 2050 . fixed -1.955	-1.896	...	
	...	
	
**converter_techParam.dat**

Technical parameters for every converter technology in the given year. The following sets have to be given:

- converter_techs: Set name of the *converter* technology
- vintage:  Year when *converter* capacity is built

| converter_techParameter | Example value | Explanation |
| ------ | ------ | ------ |
| activityUpperLimit | 0 | Limits the activity of the *converter* technology in the given year to values above the given value. Can be used e.g. for must-run technologies. |
| activityUpperLimit | 1 | Limits the activity of the *converter* technology in the given year to values below the given value. |
| freeDecom | 1 | If set to 1 no costs are associated with the decommissioning of the converter technology at the end of its lifetime. |
| lifeTime | 25 | Technical lifetime in years of a converter unit. Used for vintaging. |

### Accounting

In the accounting module the costs of the power plant are calculated. For VRE power plants, mainly investment and OMFix costs are relevant. 

**set_indicators.dat**
Examples: CO2, CarbonCost, FuelCost, Invest, OMFix, OMVar

**accounting_converterActivity.dat**

Sets:
- indicator: An accounting indicator as defined in **set_indicators** e.g. Invest or OMVar
- converter_tech: Set name of the *converter* technology
- vintage: Year when *converter* capacity is built
- activity: Set representing the activity modes

| accounting_converterActivity_parameter | Example value | Explanation |
| ------ | ------ | ------ |
| perActivity | 0.001 | Set OMVar per activity for the onshore wind power plant to 0.001 to indicate the cost of using the power plant, i.e. 0.001 M€/GWh. |

**accounting_converterUnits.dat**

Sets:
- indicator: An accounting indicator as defined in **set_indicators** e.g. Invest or OMVar
- converter_tech:  Set name of a *converter* technology for which accounting should be done
- vintage: Year when *converter* capacity is built

| accounting_converterUnits_parameter | Example value | Explanation |
| ------ | ------ | ------ |
| amorTime | 40 | Set to 40 for "Invest" indicator to use an amortization time of 40 years. |
| interest | 0.05 | Set to 0.05 for "Invest" indicator to indicate an interest rate of 5% for the calculation of the annuity factor. |
| perUnitBuild | 1500 | Set to 1500 for "Invest" indicator to specify investment costs of 1500 M€/GW. |
| perUnitTotal | 60 | Set to 60 for "OMFix" indicator to indicate OMFix costs of 60 M€/GW. |
| useAnnuity | 1 | Set to one for "Invest" indicator to indicate that the cost should be calculated as annuities instead of absolute cost. |

**accounting_perIndicator.dat**

| accounting_perIndicator_parameter | Example value | Explanation |
| ------ | ------ | ------ |
| perIndicator | Set CarbonCost for CO2 emission to 0.06 to indicate a cost of 0.06 M€/kt_CO2. Futhermore, you can link the different cost components, such as CO2 costs, fuel costs, OMVar, and OMFix, to the total system costs by setting a value of 1 for each. |

## Data sources



# References

[1] Y. Scholz, 2012. Renewable energy based electricity supply at low costs : development of the REMix model and application for Europe. Dissertation. Online: https://elib.uni-stuttgart.de/bitstream/11682/2032/1/thesis_ysdruck.pdf

[2] S. Pfenninger and I. Staffell, 2016. Long-term patterns of European PV output using 30 years of validated hourly reanalysis and satellite data. Energy, 114, 1251–1265. Online: https://dx.doi.org/10.1016/j.energy.2016.08.060

[3] I. Staffell and S. Pfenninger, 2016. Using Bias-Corrected Reanalysis to Simulate Current and Future Wind Power Output. Energy, 114, 1224–1239. Online: https://dx.doi.org/10.1016/j.energy.2016.08.068

[4] S. Collins, P. Deane, B. Ó Gallachóir, S. Pfenninger, I. Staffell. 2018. Impacts of Inter-annual Wind and Solar Variations on the European Power System. Joule, 2(10), 2076-2090. Online: https://doi.org/10.1016/j.joule.2018.06.020