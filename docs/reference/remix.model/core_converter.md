---
title: Core converter
lang: en-UK
---
 # core_converter
 The equations in this file describe the converters in the model. 
 ## Input Files
 ### converter_capacityParam
 Capacity parameters describe the expansion boundary conditions.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| unitsBuild | Units Build | Exogenously given units to be built in a given year. | minimum:0;lessThan:[unitsUpperLimit] |
| unitsLowerLimit | Units Lower Limit | Lower limit on total units for all vintage classes. | minimum:0;lessThan:[unitsBuild,unitsUpperLimit] |
| unitsUpperLimit | Units Upper Limit | Upper limit on total number of units of all vintage classes. | minimum:0 |
| noExpansion | No Expansion | Prevent expansion beyond exogenous capacity expansion. | enum:[0,1] |
 
 ### converter_techParam
 Technology parameters describe the operational properties of the converter.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| lifeTime | Technology Lifetime | Technical life time of the unit for calculating decommissioning. | minimum:0 |
| freeDecom | Free Decommissioning | Allow decommissioning of the unit before the end of the technical life time. | enum:[0,1] |
| mipUnits | MIP Units | Model the units of the technology as integer values. | enum:[0,1] |
| mipDispatch | MIP Dispatch | Track online state of units as integer values. | enum:[0,1] |
| activityLowerLimit | Activity Lower Limit | Lower limit for the sum of all activity factors. | minimum:0;lessThan:[activityUpperLimit] |
| activityUpperLimit | Activity Upper Limit | Upper limit for the sum of all activity factors. | minimum:0 |
| activityRampLimit | Activity Ramping Limit | Maximum change of total activity per unit and time step. | minimum:0;lessThan:[activityUpperLimit] |
| startupLimit | Startup Limit | Number of startups allowed per unit. | minimum:0 |
| minUptime | Minimum Uptime | Minimum number of simulation intervals a unit is required to remain online after startup. | minimum:0 |
| minDowntime | Minimum Downtime | Minimum number of simulation intervals a unit is required to remain offline after shutdown. | minimum:0 |
| mipPartialLoadMin | MIP Partial Load Minimum | This parameter indicates if at least one of the units' activities has a minimum load requirement. | minimum:0;lessThan:[mipPartialLoadMax] |
| mipPartialLoadMax | MIP Partial Load Maximum | This parameter indicates if at least one of the units' activities has a maximum load requirement. | minimum:0 |
| mipDetailedPartialLoad | MIP Detailed Partial Load | Units in a certain mode can access all activities which do not require a stricter mode. This increases computational complexity. | enum:[0,1] |
 
 ### converter_activityProfile
 Activity profiles set the limits of converter activities per time step.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| lower | Lower profile | Lower profile for converter activity |  |
| upper | Upper profile | Upper profile for converter activity |  |
| fixed | Fixed profile | Fixed profile for converter activity |  |
 
 ### converter_coefficient
 Converter coefficients are used to indicate the rates at which the commodities are transformed by the activities.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| coefficient | Converter Coefficients | Coefficients for commodities per activity. Negative values indicate inputs, positive values outputs. |  |
| constant | Constant Commodity Production | Constant commodity production or usage which is independent of the unit load. |  |
| minLoad | Minimum Load | Minimum required total unit load to gain access to this activity. |  |
| maxLoad | Maximum Load | Maximum allowed total unit load to gain access to this activity. |  |
 
 ### converter_coefficientprofile
 Converter coefficient profiles are used to assign coefficient values to individual time steps.
 ## Equations
 ### Converter Units Balance
 Ensures that the total units are consistent with the built and decommissioned units.
 
$$
\color{black}{conv\_unitsTotal}_{n, y, p\_conv, v} = \color{black}{conv\_unitsTotal}_{n, y-1, p\_conv, v}   + \color{black}{conv\_unitsBuild}_{n, y, p\_conv, v}   - \color{black}{conv\_unitsDecom}_{n, y, p\_conv, v} 
$$

$$
\forall{ n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \vee \color{black}{conv\_usedTech}_{n, y-1, p\_conv, v} )
$$
 
 ### Converter Units Fixed Decommission
 Restricts the fixed decommissioning of units over the planning period.
 
$$
\displaystyle \sum_{y |  ( \color{black}{y.val}  \leq   ( \color{black}{y.val} - \color{black}{conv\_techParam}_{p\_conv, v, lifeTime} )  ) } ( \color{black}{conv\_unitsBuild}_{n, y, p\_conv, v}   )  = \displaystyle \sum_{y |  ( \color{black}{y.val}  \leq  \color{black}{y.val} ) } ( \color{black}{conv\_unitsDecom}_{n, y, p\_conv, v}   )
$$

$$
\forall{ n, y_{y}, p\_conv, v}  ~ | ~ (  ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \vee \color{black}{conv\_usedTech}_{n, y-1, p\_conv, v} ) \wedge  ( \neg  ( \color{black}{conv\_techParam}_{p\_conv, v, freeDecom}  =  1 )  )  )
$$
 
 ### Converter Units Free Decommission
 Restricts the free decommissioning of units over the planning period.
 
$$
\displaystyle \sum_{y |  ( \color{black}{y.val}  \leq   ( \color{black}{y.val} - \color{black}{conv\_techParam}_{p\_conv, v, lifeTime} )  ) } ( \color{black}{conv\_unitsBuild}_{n, y, p\_conv, v}   )  \leq \displaystyle \sum_{y |  ( \color{black}{y.val}  \leq  \color{black}{y.val} ) } ( \color{black}{conv\_unitsDecom}_{n, y, p\_conv, v}   )
$$

$$
\forall{ n, y_{y}, p\_conv, v}  ~ | ~ (  ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \vee \color{black}{conv\_usedTech}_{n, y-1, p\_conv, v} ) \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, freeDecom}  =  1 )  )
$$
 
 ### Converter Units Upper Limit
 Upper bound for the total number of units.
 
$$
\displaystyle \sum_{v | \color{black}{conv\_usedTech}_{n, y, p\_conv, v}}\color{black}{conv\_unitsTotal}_{n, y, p\_conv, v} \leq \color{black}{conv\_capacityParam}_{n, y, p\_conv, unitsUpperLimit}
$$

$$
\forall{ n, y, p\_conv}  ~ | ~ (  ( \color{black}{conv\_capacityParam}_{n, y, p\_conv, unitsUpperLimit}  \geq  0 )  \wedge  ( \color{black}{conv\_capacityParam}_{n, y, p\_conv, unitsUpperLimit}  <  INF )  \wedge  ( \color{black}{conv\_capacityParam}_{n, y, p\_conv, unitsUpperLimit}  \neq  \color{black}{conv\_capacityParam}_{n, y, p\_conv, unitsLowerLimit} )  )
$$
 
 ### Converter Units Lower Limit
 Lower bound for the total number of units.
 
$$
\displaystyle \sum_{v | \color{black}{conv\_usedTech}_{n, y, p\_conv, v}}\color{black}{conv\_unitsTotal}_{n, y, p\_conv, v} \geq \color{black}{conv\_capacityParam}_{n, y, p\_conv, unitsLowerLimit}
$$

$$
\forall{ n, y, p\_conv}  ~ | ~ (  ( \color{black}{conv\_capacityParam}_{n, y, p\_conv, unitsLowerLimit}  >  0 )  \wedge  ( \color{black}{conv\_capacityParam}_{n, y, p\_conv, unitsLowerLimit}  \neq  \color{black}{conv\_capacityParam}_{n, y, p\_conv, unitsUpperLimit} )  )
$$
 
 ### Converter Units Total MIP
 Fixes the total number of units to the corresponding integer variable.
 
$$
\color{black}{conv\_unitsTotal}_{n, y, p\_conv, v} = \color{black}{conv\_unitsTotal_MIP}_{n, y, p\_conv, v}
$$

$$
\forall{ n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipUnits}  =  1 )  )
$$
 
 ### Converter Units Online MIP
 Fixes the number of online units to the corresponding integer variable.
 
$$
\color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v} = \color{black}{conv\_unitsOnline_MIP}_{t, n, y, p\_conv, v}
$$

$$
\forall{ t, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipDispatch}  =  1 )  )
$$
 
 ### Converter Activity Lower Limit
 Lower limit on the activity.
 
$$
\displaystyle \sum_{a | \color{black}{conv\_usedAct}_{p\_conv, v, a}}\color{black}{conv\_activity}_{t, n, y, p\_conv, v, a} \geq \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, lower} \cdot \color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v}
$$

$$
\forall{ t, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  ( \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, lower}  >  0 )  \wedge  ( \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, lower}  \neq  \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, upper} )  \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMin}  =  0 )  )
$$
 
 ### Converter Activity Upper Limit
 Upper limit on the activity.
 
$$
\displaystyle \sum_{a | \color{black}{conv\_usedAct}_{p\_conv, v, a}}\color{black}{conv\_activity}_{t, n, y, p\_conv, v, a} \leq \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, upper} \cdot \color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v}
$$

$$
\forall{ t, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  ( \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, upper}  \geq  0 )  \wedge  ( \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, upper}  \neq  \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, lower} )  )
$$
 
 ### Converter Positive Ramping
 Positive ramping of unit activity.
 
$$
\color{black}{conv\_rampPos}_{t, n, y, p\_conv, v} \geq \displaystyle \sum_{a | \color{black}{conv\_usedAct}_{p\_conv, v, a}} ( \color{black}{conv\_activity}_{t, n, y, p\_conv, v, a} - \color{black}{conv\_activity}_{t-1, n, y, p\_conv, v, a} )
$$

$$
\forall{ t_{t}, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge \color{black}{conv\_useRampPos}_{n, y, p\_conv, v} )
$$
 
 ### Converter Negative Ramping
 Negative ramping of unit activity.
 
$$
\color{black}{conv\_rampNeg}_{t, n, y, p\_conv, v} \geq -\displaystyle \sum_{a | \color{black}{conv\_usedAct}_{p\_conv, v, a}} ( \color{black}{conv\_activity}_{t, n, y, p\_conv, v, a} - \color{black}{conv\_activity}_{t-1, n, y, p\_conv, v, a} )
$$

$$
\forall{ t_{t}, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge \color{black}{conv\_useRampNeg}_{n, y, p\_conv, v} )
$$
 
 ### Converter Ramping Limit
 Restrict ramping up of unit activity.
 
$$
\displaystyle \sum_{a | \color{black}{conv\_usedAct}_{p\_conv, v, a}} ( \color{black}{conv\_activity}_{t, n, y, p\_conv, v, a} - \color{black}{conv\_activity}_{t-1, n, y, p\_conv, v, a} )  \leq \color{black}{conv\_techParam}_{p\_conv, v, activityRampLimit} \cdot \color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v}
$$

$$
\forall{ t_{t}, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, activityRampLimit}  >  0 )  )
$$
 
 ### Converter MIP Units Online
 Restrict ramping up of unit activity.
 
$$
\color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v} = \color{black}{conv\_unitsTotal}_{n, y, p\_conv, v}
$$

$$
\forall{ t, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipDispatch}  =  0 )  )
$$
 
 ### Converter MIP Units Shutting Down
 Allow shutting down units.
 
$$
\color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v} \leq \color{black}{conv\_unitsTotal}_{n, y, p\_conv, v}
$$

$$
\forall{ t, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipDispatch}  =  1 )  )
$$
 
 ### Converter Activity Startups
 Variable counting the number of unit startups.
 
$$
\color{black}{conv\_unitStartups}_{t, n, y, p\_conv, v} \geq \color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v} - \color{black}{conv\_unitsOnline}_{t-1, n, y, p\_conv, v}
$$

$$
\forall{ t_{t}, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipDispatch}  =  1 )  )
$$
 
 ### Converter Activity Shutdowns
 Variable tracking the number of unit shutdowns.
 
$$
\color{black}{conv\_unitShutdowns}_{t, n, y, p\_conv, v} \geq \color{black}{conv\_unitsOnline}_{t-1, n, y, p\_conv, v} - \color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v}
$$

$$
\forall{ t_{t}, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipDispatch}  =  1 )  \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, minDowntime}  >  0 )  )
$$
 
 ### Converter Activity Startup Limit
 Limit the number of startup cycles a unit can perform.
 
$$
\displaystyle \sum_{t}\color{black}{conv\_unitStartups}_{t, n, y, p\_conv, v} \leq \color{black}{conv\_techParam}_{p\_conv, v, startupLimit} \cdot \color{black}{conv\_unitsTotal}_{n, y, p\_conv, v}
$$

$$
\forall{ n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipDispatch}  =  1 )  \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, startupLimit}  >  0 )  )
$$
 
 ### Converter Units Minimum Uptime
 Require recently started units to remain online for their respective minimum uptime.
 
$$
\displaystyle \sum_{t |  ( \color{black}{uptimeSearchRange}_{t} \wedge  (  ord( \color{black}{t} )   \leq  \color{black}{conv\_techParam}_{p\_conv, v, minUptime} )  )}\color{black}{conv\_unitStartups}_{t+ (  ord( \color{black}{t} )  - \color{black}{conv\_techParam}_{p\_conv, v, minUptime} ) , n, y, p\_conv, v} \leq \color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v}
$$

$$
\forall{ t_{t}, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipDispatch}  =  1 )  \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, minUptime}  >  0 )  )
$$
 
 ### Converter Units Minimum Downtime
 Require recently shut down units to remain offline for their respective minimum downtime.
 
$$
\displaystyle \sum_{t |  ( \color{black}{downtimeSearchRange}_{t} \wedge  (  ord( \color{black}{t} )   \leq  \color{black}{conv\_techParam}_{p\_conv, v, minDowntime} )  )}\color{black}{conv\_unitShutdowns}_{t+ (  ord( \color{black}{t} )  - \color{black}{conv\_techParam}_{p\_conv, v, minDowntime} ) , n, y, p\_conv, v} \leq \color{black}{conv\_unitsTotal}_{n, y, p\_conv, v} - \color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v}
$$

$$
\forall{ t_{t}, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipDispatch}  =  1 )  \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, minDowntime}  >  0 )  )
$$
 
 ### Converter MIP Units Activity Upper Limit Minimum Required Load
 Limit activity coefficients of activities with a given load requirement or stricter to the number of units in such modes.
 
$$
\displaystyle \sum_{a |  (  ( \color{black}{conv\_activityRequirements}_{p\_conv, v, a, minLoad}  \geq  \color{black}{conv\_activityRequirements}_{p\_conv, v, a, minLoad} )  \wedge \color{black}{conv\_usedAct}_{p\_conv, v, a} )}\color{black}{conv\_activity}_{t, n, y, p\_conv, v, a} \leq \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, upper} \cdot \displaystyle \sum_{a |  (  ( \color{black}{conv\_activityRequirements}_{p\_conv, v, a, minLoad}  \geq  \color{black}{conv\_activityRequirements}_{p\_conv, v, a, minLoad} )  \wedge \color{black}{conv\_usedAct}_{p\_conv, v, a} )}\color{black}{conv\_unitsUsingActivity\_MIP}_{t, n, y, p\_conv, v, a}
$$

$$
\forall{ t, n, y, p\_conv, v, a}  ~ | ~ ( \color{black}{converter\_usedTechAct}_{n, y, p\_conv, v, a} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMin}  =  1 )  \wedge \color{black}{conv\_techParam}_{p\_conv, v, mipDetailedPartialLoad} )
$$
 
 ### Converter MIP Units Activity Upper Limit Maximum Required Load
 Limit activity coefficients of activities with a given load requirement or stricter to the number of units in such modes.
 
$$
\displaystyle \sum_{a |  (  ( \color{black}{conv\_activityRequirements}_{p\_conv, v, a, maxLoad}  \leq  \color{black}{conv\_activityRequirements}_{p\_conv, v, a, maxLoad} )  \wedge \color{black}{conv\_usedAct}_{p\_conv, v, a} )}\color{black}{conv\_activity}_{t, n, y, p\_conv, v, a} \leq \displaystyle \sum_{a |  (  ( \color{black}{conv\_activityRequirements}_{p\_conv, v, a, maxLoad}  \leq  \color{black}{conv\_activityRequirements}_{p\_conv, v, a, maxLoad} )  \wedge \color{black}{conv\_usedAct}_{p\_conv, v, a} )} ( min ( \color{black}{conv\_activityRequirements}_{p\_conv, v, a, maxLoad}, \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, upper} )  \cdot \color{black}{conv\_unitsUsingActivity\_MIP}_{t, n, y, p\_conv, v, a} )
$$

$$
\forall{ t, n, y, p\_conv, v, a}  ~ | ~ ( \color{black}{converter\_usedTechAct}_{n, y, p\_conv, v, a} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMax}  =  1 )  \wedge \color{black}{conv\_techParam}_{p\_conv, v, mipDetailedPartialLoad} )
$$
 
 ### Converter MIP Units Activity Lower Limit Minimum Required Load
 Enforce sufficient activity coefficients of activities to justify all active modes.
 
$$
\displaystyle \sum_{a |  (  ( \color{black}{conv\_activityRequirements}_{p\_conv, v, a, minLoad}  \leq  \color{black}{conv\_activityRequirements}_{p\_conv, v, a, minLoad} )  \wedge \color{black}{conv\_usedAct}_{p\_conv, v, a} )}\color{black}{conv\_activity}_{t, n, y, p\_conv, v, a} \geq \displaystyle \sum_{a |  (  ( \color{black}{conv\_activityRequirements}_{p\_conv, v, a, minLoad}  \leq  \color{black}{conv\_activityRequirements}_{p\_conv, v, a, minLoad} )  \wedge \color{black}{conv\_usedAct}_{p\_conv, v, a} )} ( max ( \color{black}{conv\_activityRequirements}_{p\_conv, v, a, minLoad}, \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, lower} )  \cdot \color{black}{conv\_unitsUsingActivity\_MIP}_{t, n, y, p\_conv, v, a} )
$$

$$
\forall{ t, n, y, p\_conv, v, a}  ~ | ~ ( \color{black}{converter\_usedTechAct}_{n, y, p\_conv, v, a} \wedge  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMin}  =  1 )  \wedge \color{black}{conv\_techParam}_{p\_conv, v, mipDetailedPartialLoad} )
$$
 
 ### Converter MIP Units Activity Upper Limit Partial Load Balance
 Enforce MIP units partial load upper limit.
 
$$
\color{black}{conv\_activity}_{t, n, y, p\_conv, v, a} \leq min ( \color{black}{conv\_activityRequirements}_{p\_conv, v, a, maxLoad}, \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, upper} )  \cdot \color{black}{conv\_unitsUsingActivity\_MIP}_{t, n, y, p\_conv, v, a}
$$

$$
\forall{ t, n, y, p\_conv, v, a}  ~ | ~ ( \color{black}{converter\_usedTechAct}_{n, y, p\_conv, v, a} \wedge  (  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMin}  =  1 )  \vee  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMax}  =  1 )  ) \wedge  ( \neg \color{black}{conv\_techParam}_{p\_conv, v, mipDetailedPartialLoad} )  )
$$
 
 ### Converter MIP Units Activity Lower Limit Partial Load Balance
 Enforce MIP units partial load lower limit.
 
$$
\color{black}{conv\_activity}_{t, n, y, p\_conv, v, a} \geq max ( \color{black}{conv\_activityRequirements}_{p\_conv, v, a, minLoad}, \color{black}{conv\_activityProfile}_{t, n, y, p\_conv, v, lower} )  \cdot \color{black}{conv\_unitsUsingActivity\_MIP}_{t, n, y, p\_conv, v, a}
$$

$$
\forall{ t, n, y, p\_conv, v, a}  ~ | ~ ( \color{black}{converter\_usedTechAct}_{n, y, p\_conv, v, a} \wedge  (  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMin}  =  1 )  \vee  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMax}  =  1 )  ) \wedge  ( \neg \color{black}{conv\_techParam}_{p\_conv, v, mipDetailedPartialLoad} )  )
$$
     
 ### Converter MIP Units Idle Online Units
 Counts idle online units at every time step
 
$$
\color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v} = \displaystyle \sum_{a | \color{black}{conv\_usedAct}_{p\_conv, v, a}}\color{black}{conv\_unitsUsingActivity\_MIP}_{t, n, y, p\_conv, v, a}
$$

$$
\forall{ t, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  (  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMin}  =  1 )  \vee  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMax}  =  1 )  ) \wedge  ( \neg \color{black}{conv\_techParam}_{p\_conv, v, mipDetailedPartialLoad} )  )
$$
    
 ### Converter MIP Units Idle Online Units Partial load
 Counts idle online units at every time step
 
$$
\color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v} \leq \displaystyle \sum_{a | \color{black}{conv\_usedAct}_{p\_conv, v, a}}\color{black}{conv\_unitsUsingActivity\_MIP}_{t, n, y, p\_conv, v, a}
$$

$$
\forall{ t, n, y, p\_conv, v}  ~ | ~ ( \color{black}{conv\_usedTech}_{n, y, p\_conv, v} \wedge  (  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMin}  =  1 )  \vee  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMax}  =  1 )  ) \wedge \color{black}{conv\_techParam}_{p\_conv, v, mipDetailedPartialLoad} )
$$
  
 ### Converter MIP activity model limit
 Converter activity model limit 
 
$$
\color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v} \geq \color{black}{conv\_unitsUsingActivity\_MIP}_{t, n, y, p\_conv, v, a}
$$

$$
\forall{ t, n, y, p\_conv, v, a}  ~ | ~ ( \color{black}{converter\_usedTechAct}_{n, y, p\_conv, v, a} \wedge  (  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMin}  =  1 )  \vee  ( \color{black}{conv\_techParam}_{p\_conv, v, mipPartialLoadMax}  =  1 )  ) \wedge \color{black}{conv\_techParam}_{p\_conv, v, mipDetailedPartialLoad} )
$$
  
