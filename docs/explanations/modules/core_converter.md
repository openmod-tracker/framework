---
title: "core_converter.gms"
lang: en-US
---

# Converter

## General concept

The code for the converter is included in core_converter.gms.

## Advanced features

You can find a more detailed explanation of the [MIP features](https://miso.pages.gitlab.dlr.de/docs/explanations/features/MIP.html).
There is also a more detailed explanation on the modeling of outages at the [resilience section](https://miso.pages.gitlab.dlr.de/docs/explanations/features/resilience.html#translating-the-effects-of-an-earthquake-into-model-parameters).

In the following table you can see which modifications you have to make to your data to use the different features.

| Feature | Modification |
| ------ | ------ |
| MIP expansion | The converter_tech_Parameter "mipUnits" has to be set to 1 in converter_techParam.dat for the technologies and years where descrete expansion is wanted. |
| Minimum up/downtime | The converter_tech_Parameters "minUptime" and/or "minDowntime" need to be set to the according amount of minimum time steps. Furthermore, the converter_tech_Parameter "mipDispatch" has to be set to 1 in converter_techParam.dat for the technologies and years where a minimum up- or downtime should be applied so that the units can be shut down. "mipUnits" will automatically be set to 1. |
| Partial load | The converter_tech_Parameter "mipDispatch" has to be set to 1 in converter_techParam.dat for the technologies and years where you want to make use of the partial load feature. You also have to set a value to the converter_coefficient_parameters "minLoad" and/or "maxLoad" for the according technologies, vintages, activities and commodities. You can then for example set different "coefficient" values for each activity in converter_coefficient.dat. |
| Outages | You have to include the converter_outageProfile.dat-file and while executing the model you have to set --method=resilience. |

## Config files

### set_converter_techs.dat
In this file all converter technologies are listed that can be used within your model.
| :exclamation: prior to release 0.3.2: All converter technologies need to be added to the set_converter_techs.dat-file in the top-most scenario since sets will not be inherited from subscenarios! |
|------------------------------------------------------------|

### set_activities.dat
All modes with which the converter technologies can be operated need to be added here.
Examples: Charge (for the charging mode of a storage), Powergen (for the mode in which a converter produces electricity), Curtailment (for the mode in which a renewable power plant is shut down), …
If you would like to use the partial load feature, all activity modes that should be available for this feature need to be defined here as well.
| :exclamation: prior to release 0.3.2: All activity modes need to be added to the set_activity.dat-file in the top-most scenario since sets will not be inherited from subscenarios! |
|------------------------------------------------------------|

### set_commodities.dat
In this file all commodities are listed that can be used and converted by the converter technologies.
Examples: Electricity, Coal, Biomass, Hydrogen, …
| :exclamation: prior to release 0.3.2: All commodities need to be added to the set_commodities.dat-file in the top-most scenario since sets will not be inherited from subscenarios! |
|------------------------------------------------------------|

### converter_coefficient.dat

_(deprecated name: converter_activityParam.dat)_

**Set dependency:** converter_techs, vintage, activity, commodity, converter_coefficient_parameter

| converter_coefficient_parameter | Requirement | Explanation |
| ------ | ------ | ------ |
| coefficient | required | This coefficient indicates the used or provided commodities per unit in full load. Negative values indicate inputs, positive values indicate outputs. If a unit is run in partial load, the commodities will be accounted for proportionately. |
| constant | optional | Constant commodity production or usage which is independent of the unit load. |
| minLoad | optional | Minimum required unit load to gain access to this activity mode. |
| maxLoad | optional | Maximum allowed unit load to gain access to this activity mode. |

### converter_capacityParam.dat

**Set dependency:** nodesData, years, converter_techs, converter_capacity_Parameter

| converter_capacity_Parameter | Requirement | Explanation |
| ------ | ------ | ------ |
| unitsBuild | optional | Exogenously given units to be built in a given year. Can be used for path optimization. |
| unitsLowerLimit | required | Lower limit on total units for all vintage classes. This parameter indicates the minimum number of units that need to be expanded by the optimizer. This can be used to indicate the units that are already existing. |
| unitsUpperLimit | required | Upper limit on total number of units of all vintage classes. The difference between the unitsUpperLimit and the unitsLowerLimit indicates the number of units that can be optimized. |
| unitsDelta | optional | Maximum allowed delta of units per year. This feature is not included in the code as of today (20.10.2021). |
| optimize | optional | Deprecated. This parameter is not used anymore in the code and will lead to errors if still used. |

### converter_techParam.dat

**Set dependency:** converter_techs, vintage, converter_tech_Parameter

| converter_tech_Parameter | Requirement | Explanation |
| ------ | ------ | ------ |
| lifeTime | required | Technical life time of the unit for calculating decommissioning. A life time of zero means that the technology is not available. |
| freeDecom | optional | Allow decommissioning of the unit before the end of the technical life time. |
| mipUnits | optional | Model the units of the technology as integer values. |
| mipDispatch | optional | Track online status of units as integer values. |
| activityLowerLimit | optional | Lower limit for the sum of all activity factors. |
| activityUpperLimit | optional | Upper limit for the sum of all activity factors. |
| activityRampLimit | optional | Maximum change of total activity per unit and timestep. |
| startupLimit | optional | Number of startups allowed per unit. |
| minUptime | optional | Minimum number of timesteps a unit is required to remain online after startup. |
| minDowntime | optional | Minimum number of timesteps a unit is required to remain offline after shutdown. |
| mipPartialLoadMin | optional | This parameter indicates if at least one of the units' activities has a minimum load requirement. |
| mipPartialLoadMax | optional | This parameter indicates if at least one of the units' activities has a maximum load requirement. |
| mipDetailedPartialLoad | optional | Units in a certain mode can access all activities which do not require a stricter mode. Furthermore, one unit can use several activities. This increases computational complexity. |

### converter_activityProfile.dat

**Set requirements:** nodesData, converter_techs, vintage, converter_activityProfile_Parameter, timeModel

| converter_activityProfile_Parameter | Requirement | Explanation |
| ------ | ------ | ------ |
| lower | optional | Lower profile for converter activity. |
| upper | optional | Upper profile for converter activity. |
| fixed | optional | Fixed profile for converter activity. |

### converter_outageProfile.dat

_(deprecated name: converter_functionalityParam.dat)_

**Set requirements:** nodesData, years, converter_techs, timeModel

changes in the making…


## Overview accounting

### accounting_converterActivity.dat

### accounting_converterUnits.dat

## Best practice
