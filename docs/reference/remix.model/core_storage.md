---
title: Core storage
lang: en-UK
---
 # core_storage
 ## Input Files
 ### storage_reservoirParam
 Storage reservoir parameters describe the expansion boundary conditions for storage.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| unitsBuild | Units Build | Exogenously given units to be built in a given year. | minimum:0 |
| unitsLowerLimit | Units Lower Limit | Lower limit on total number of units for all vintage classes. | minimum:0;lessThan:[unitsBuild,unitsUpperLimit] |
| unitsUpperLimit | Units Upper Limit | Upper limit on total number of units for all vintage classes. | minimum:0;moreThan:[unitsBuild] |
| noExpansion | No Expansion | Prevent expansion beyond exogenous capacity expansion. | enum:[0,1] |

 ### storage_techParam
 Storage technology parameters describe the operational properties of the storage.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| lifeTime | Technical lifetime | Technical lifetime of the unit for calculating decommissioning. | minimum:0 |
| freeDecom | Free decommissioning | Allow decommissioning of the unit before the end of the technical life time. | enum:[0,1] |
| mipUnits | MIP units | Model the units of the technology as integer values. | enum:[0,1] |
| levelLowerLimit | Storage level lower limit | Factor per unit for the lower limit of the storage level. |  |
| levelUpperLimit | Storage level upper limit | Factor per unit for the upper limit of the storage level. |  |
| annualDegradation | Annual Degradation | Yearly reduction of upper limit due to storage unit degradation. |  |
| usageDegradation | Usage Degradation | Indicate whether the storage unit has charge-based degradation states. | enum:[0,1] |
| sequentialDegradationStates | Sequential Degradation States | The unit states of degradation have to be used in sequential order and can only involve two neighboring states of degradation at any time. |  |
| sequentialSoC | Sequential SoC | The unit states of charge have to be used in sequential order and can only involve two neighboring SoCs at any time. |  |
| maxCRate | Max Charging Rate | Maximum charging rate in unit capacities per hour. |  |
| maxERate | Max Discharging Rate | Maximum discharging rate in unit capacities per hour. | minimum:0 |

 ### storage_sizeParam
 Storage size parameters set the size and self discharge rate of storage per unit and time step.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| size | Size coefficient | Coefficient for reservoir size per unit. | minimum:0 |
| selfdischarge | Self discharge rate | Rate of self discharge per time step relative to the current state of charge. |  |
| selfdischargeAbs | Absolute self discharge | Absolute rate of self discharge per time step. |  |
 
 ### storage_SoCParam
 Storage state-of-charge (SoC) parameters describe SOC-dependent storage characteristics.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| SoC | State of charge | Nominal SoC of this state. |  |
| cRate | Maximum charge rate | Maximum charge rate at current SoC. |  |
| eRate | Minimum charge rate | Maximum discharge rate at current SoC. |  |
| selfdischarge | Self discharge (SoC) | self-discharge rate at current SoC. |  |
 
 ### storage_degradationParam
 Storage degradation parameters describe the degradation of the storage.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| remainingCapacity | Remaining capacity coefficient | Coefficient of remaining reservoir capacity per unit in given degradation state. |  |
| maxFullCycles | Maximum full charge cycles | Maximum number of full charge cycles a unit can remain in the given state. |  |
 
 ### storage_levelProfile
 Storage level profiles set the limits of storage activities at an hourly level.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| lower | Lower storage level profile | Lower profile for storage level. |  |
| upper | Upper storage level profile | Upper profile for storage level. |  |
| fixed | Fixed storage level profile | Fixed profile for storage level. |  |

 ## Equations
 ### Storage Units Balance
 Ensures that the total units are consistent with the built and decommissioned units.
 
$$
\color{black}{stor_unitsTotal}_{n, y, p\_stor, v} = \color{black}{stor_unitsTotal}_{n, y-1, p\_stor, v}   + \color{black}{stor_unitsBuild}_{n, y, p\_stor, v}   - \color{black}{stor_unitsDecom}_{n, y, p\_stor, v} 
$$

$$
\forall{ n, y, p\_stor, v}  ~ | ~ ( \color{black}{stor_usedTech}_{n, y, p\_stor, v} \vee \color{black}{stor_usedTech}_{n, y-1, p\_stor, v} )
$$

 ### Storage Units Fixed Decommission
 Restricts the fixed decommissioning of storage units over the planning period.
 
$$
\displaystyle \sum_{y |  ( \color{black}{y.val}  \leq   ( \color{black}{y.val} - \color{black}{stor_techParam}_{p\_stor, v, lifeTime} )  ) } ( \color{black}{stor_unitsBuild}_{n, y, p\_stor, v}   )  = \displaystyle \sum_{y |  ( \color{black}{y.val}  \leq  \color{black}{y.val} ) } ( \color{black}{stor_unitsDecom}_{n, y, p\_stor, v}   )
$$

$$
\forall{ n, y_{y}, p\_stor, v}  ~ | ~ (  ( \color{black}{stor_usedTech}_{n, y, p\_stor, v} \vee \color{black}{stor_usedTech}_{n, y-1, p\_stor, v} ) \wedge  ( \neg  ( \color{black}{stor_techParam}_{p\_stor, v, freeDecom}  =  1 )  )  )
$$

 ### Storage Units Free Decomission
 Restricts the free decommissioning of storage units over the planning period.
 
$$
\displaystyle \sum_{y |  ( \color{black}{y.val}  \leq   ( \color{black}{y.val} - \color{black}{stor_techParam}_{p\_stor, v, lifeTime} )  ) } ( \color{black}{stor_unitsBuild}_{n, y, p\_stor, v}   )  \leq \displaystyle \sum_{y |  ( \color{black}{y.val}  \leq  \color{black}{y.val} ) } ( \color{black}{stor_unitsDecom}_{n, y, p\_stor, v}   )
$$

$$
\forall{ n, y_{y}, p\_stor, v}  ~ | ~ (  ( \color{black}{stor_usedTech}_{n, y, p\_stor, v} \vee \color{black}{stor_usedTech}_{n, y-1, p\_stor, v} ) \wedge  ( \color{black}{stor_techParam}_{p\_stor, v, freeDecom}  =  1 )  )
$$

 ### Storage Units Lower Limit
 Lower bound for the total number of storage units.
 
$$
\displaystyle \sum_{v | \color{black}{stor_usedTech}_{n, y, p\_stor, v}}\color{black}{stor_unitsTotal}_{n, y, p\_stor, v} \geq \color{black}{stor_reservoirParam}_{n, y, p\_stor, unitsLowerLimit}
$$

$$
\forall{ n, y, p\_stor}  ~ | ~ ( \color{black}{stor_reservoirParam}_{n, y, p\_stor, unitsLowerLimit}  >  0 )
$$

 ### Storage Units Upper Limit
 Upper bound for the total number of storage units.
 
$$
\displaystyle \sum_{v | \color{black}{stor_usedTech}_{n, y, p\_stor, v}}\color{black}{stor_unitsTotal}_{n, y, p\_stor, v} \leq \color{black}{stor_reservoirParam}_{n, y, p\_stor, unitsUpperLimit}
$$

$$
\forall{ n, y, p\_stor}  ~ | ~ (  ( \color{black}{stor_reservoirParam}_{n, y, p\_stor, unitsUpperLimit}  \geq  0 )  \wedge  ( \color{black}{stor_reservoirParam}_{n, y, p\_stor, unitsUpperLimit}  <  INF )  )
$$

 ### Storage Units Total MIP
 Fixes the total number of storage units to the corresponding integer variable.
 
$$
\color{black}{stor_unitsTotal}_{n, y, p\_stor, v} = \color{black}{stor_unitsTotal_MIP}_{n, y, p\_stor, v}
$$

$$
\forall{ n, y, p\_stor, v}  ~ | ~ ( \color{black}{stor_usedTech}_{n, y, p\_stor, v} \wedge  ( \color{black}{stor_techParam}_{p\_stor, v, mipUnits}  =  1 )  )
$$

 ### Storage Level Lower Limit
 Lower limit on the storage level.
 
$$
\color{black}{stor_level}_{t, n, y, p\_stor, v, c} \geq \color{black}{stor_levelProfile}_{t, n, y, p\_stor, v, lower} \cdot \color{black}{stor_sizeParam}_{p\_stor, v, c, size} \cdot \color{black}{stor_unitsTotal}_{n, y, p\_stor, v}
$$

$$
\forall{ t, n, y, p\_stor, v, c}  ~ | ~ ( \color{black}{stor_usedTechCom}_{n, y, p\_stor, v, c} \wedge  ( \color{black}{stor_levelProfile}_{t, n, y, p\_stor, v, lower}  >  0 )  )
$$

 ### Storage Level Upper Limit
 Upper limit on the storage level.
 
$$
\color{black}{stor_level}_{t, n, y, p\_stor, v, c} \leq \color{black}{stor_levelProfile}_{t, n, y, p\_stor, v, upper} \cdot \color{black}{stor_sizeParam}_{p\_stor, v, c, size} \cdot \color{black}{stor_unitsTotal}_{n, y, p\_stor, v}
$$

$$
\forall{ t, n, y, p\_stor, v, c}  ~ | ~ ( \color{black}{stor_usedTechCom}_{n, y, p\_stor, v, c} \wedge  ( \neg \color{black}{storage\_hasDegradation}_{p\_stor, v} )  \wedge  ( \color{black}{stor_levelProfile}_{t, n, y, p\_stor, v, upper}  \geq  0 )  )
$$

 ### Storage Level Upper Limit (degradation)
 Upper limit on the storage level if the storage technology accounts for degradation.
 
$$
\color{black}{stor_level}_{t, n, y, p\_stor, v, c} \leq \color{black}{stor_levelProfile}_{t, n, y, p\_stor, v, upper} \cdot \color{black}{stor_sizeParam}_{p\_stor, v, c, size} \cdot \displaystyle \sum_{degradation\_states, yearsCom | \color{black}{storage\_usedDegradation}_{p\_stor, v, degradation\_states}} (  ( \color{black}{storage\_degradationParam}_{p\_stor, v, degradation\_states, remainingCapacity} -  ( \color{black}{y.val} - \color{black}{yearsCom.val} )  \cdot \color{black}{stor_techParam}_{p\_stor, v, annualDegradation} )  \cdot \color{black}{storage\_unitsStateTracker}_{n, y, yearsCom, p\_stor, v, degradation\_states} )
$$

$$
\forall{ t, n, y, p\_stor, v, c}  ~ | ~ ( \color{black}{stor_usedTechCom}_{n, y, p\_stor, v, c} \wedge \color{black}{storage\_hasDegradation}_{p\_stor, v} \wedge  ( \color{black}{stor_levelProfile}_{t, n, y, p\_stor, v, upper}  \geq  0 )  )
$$

