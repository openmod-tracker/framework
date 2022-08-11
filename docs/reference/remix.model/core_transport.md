---
title: Core transport
lang: en-UK
---
 # core_transport
 The equations in this file describe the commodity transport in the model.
 ### transport_linesParam
 Transport line parameters describe the unit building and decommissioning of transport lines.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| linesBuild | Lines build | Exogenously given lines to be built in a given year | minimum:0;lessThan:[linesUpperLimit] |
| linesLowerLimit | Lines lower limit | Lower limit on total lines for all vintage classes | minimum:0;lessThan:[linesBuild,linesUpperLimit] |
| linesUpperLimit | Lines upper limit | Upper limit on total number of lines of all vintage classes | minimum:0 |
| linesDelta | Lines delta | Maximum allowed delta of lines per year | minimum:0 |
| noExpansion | Prevent expansion | Prevent expansion beyond exogenous capacity expansion | enum:[0,1] |
| circuits | Circuits | Number of electrical circuits used for DC-opf reactance calculation | minimum:0 |

 ### transport_techParam
 Transport tech parameters describe the operational properties of the transport lines.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| lifeTime | Technical lifetime | Technical life time of the unit for calculating decommissioning. | minimum:0 |
| freeDecom | Free decommissioning | Allow decommissioning of the unit before the end of the technical life time. | enum:[0,1] |
| mipLines | MIP lines | Model the lines of the technology as integer values. | enum:[0,1] |
| flowUnidirectional | Flow unidirectional | Allow lines to be used in only one direction (start to end). | enum:[0,1] |
| flowLowerLimit | Flow lower limit | Lower limit for the flow factor per line. | minimum:0;lessThan:[flowUpperLimit] |
| flowUpperLimit | Flow upper limit | Upper limit for the flow factor per line. | minimum:0 |

 ### transport_coefficient
 Transport coefficients describe the flow properties of the transport lines.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| coefficient | Coefficient | Coefficient for maximum commodity flow per line. | minimum:0 |
| size | Capacity per line | Deprecated with 0.2.0: Rated capacity and commodity per line. |  |
| fixedLoss | Fixed loss | Deprecated with 0.2.0: Fixed loss per line independent of line length. |  |

 ### transport_coefPerFlow
 Transport coefficients per flow describe the effect of flow events on transport lines.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| coefPerFlow | Coefficient per flow | Coefficients for losses and gains per flow. |  |

 ### transport_coefPerDistance
 Transport coefficients per distance describe the effect of flow events on transport lines as function of the distance.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| coefPerDistance | Coefficient per distance | Coefficients for losses and gains per flow times distance. |  |

 ### transport_reactPerDistance
 Transport reactance per distance can be given for electrical power lines.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| reactPerDistance | Reactance per distance | Electrical reactance per distance. |  |

 ### transport_lossParam (deprecated)
 Transport loss parameters describe length-specific losses per technology.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| specLoss | Specific loss | Deprecated with 0.2.0: Length-specific loss per technology and distance type. |  |
| specReactance | Specific reactance | Deprecated with 0.2.0: Length-specific reactance per technology and distance type. |  |

 ### transport_distanceParam
 Transport distance parameters define the length of transmission lines.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| distance | Distance | Physical distance between two regions. | minimum:0 |

 ### transport_gridSegments
 Used to specify calculation method for certain grid segments.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| useDCopf | Use DC optimal power flow | Use DC optimal power flow for the grid segment with all contained link and transport technology combinations | enum:[0,1] |

 ## Equations
 ### Transport Lines Balance
 Ensures that the transport between nodes is balanced.
 
$$
\color{black}{tran_linesTotal}_{l, y, p_tran, v} = \color{black}{tran_linesTotal}_{l, y-1, p_tran, v}   + \color{black}{tran_linesBuild}_{l, y, p_tran, v}   - \color{black}{tran_linesDecom}_{l, y, p_tran, v} 
$$

$$
\forall{ l, y, p_tran, v}  ~ | ~ ( \color{black}{tran_usedTech}_{l, y, p_tran, v} \vee \color{black}{tran_usedTech}_{l, y-1, p_tran, v} )
$$

 ### Transport Lines Fixed Decommissioning
 Balances fixed line decommissioning.
 
$$
\displaystyle \sum_{y |  ( \color{black}{y.val}  \leq   ( \color{black}{y.val} - \color{black}{tran_techParam}_{p_tran, v, lifeTime} )  ) } ( \color{black}{tran_linesBuild}_{l, y, p_tran, v}   )  = \displaystyle \sum_{y |  ( \color{black}{y.val}  \leq  \color{black}{y.val} ) } ( \color{black}{tran_linesDecom}_{l, y, p_tran, v}   )
$$

$$
\forall{ l, y_{y}, p_tran, v}  ~ | ~ (  ( \color{black}{tran_usedTech}_{l, y, p_tran, v} \vee \color{black}{tran_usedTech}_{l, y-1, p_tran, v} ) \wedge  ( \neg  ( \color{black}{tran_techParam}_{p_tran, v, freeDecom}  =  1 )  )  )
$$

 ### Transport Lines Free Decommissioning
 Balances free line decommissioning.
 
$$
\displaystyle \sum_{y |  ( \color{black}{y.val}  \leq   ( \color{black}{y.val} - \color{black}{tran_techParam}_{p_tran, v, lifeTime} )  ) } ( \color{black}{tran_linesBuild}_{l, y, p_tran, v}   )  \leq \displaystyle \sum_{y |  ( \color{black}{y.val}  \leq  \color{black}{y.val} ) } ( \color{black}{tran_linesDecom}_{l, y, p_tran, v}   )
$$

$$
\forall{ l, y_{y}, p_tran, v}  ~ | ~ (  ( \color{black}{tran_usedTech}_{l, y, p_tran, v} \vee \color{black}{tran_usedTech}_{l, y-1, p_tran, v} ) \wedge  ( \color{black}{tran_techParam}_{p_tran, v, freeDecom}  =  1 )  )
$$

 ### Transport Lines Lower Limit
 Ensures line capacity lower limits.
 
$$
\displaystyle \sum_{v | \color{black}{tran_usedTech}_{l, y, p_tran, v}}\color{black}{tran_linesTotal}_{l, y, p_tran, v} \geq \color{black}{tran_linesParam}_{l, y, p_tran, linesLowerLimit}
$$

$$
\forall{ l, y, p_tran}  ~ | ~ ( \color{black}{tran_linesParam}_{l, y, p_tran, linesLowerLimit}  >  0 )
$$

 ### Transport Lines Upper Limit
 Ensures line capacity upper limits.
 
$$
\displaystyle \sum_{v | \color{black}{tran_usedTech}_{l, y, p_tran, v}}\color{black}{tran_linesTotal}_{l, y, p_tran, v} \leq \color{black}{tran_linesParam}_{l, y, p_tran, linesUpperLimit}
$$

$$
\forall{ l, y, p_tran}  ~ | ~ (  ( \color{black}{tran_linesParam}_{l, y, p_tran, linesUpperLimit}  \geq  0 )  \wedge  ( \color{black}{tran_linesParam}_{l, y, p_tran, linesUpperLimit}  <  INF )  )
$$

 ### Transport Lines Total MIP
 Ensures number of MIP lines.
 
$$
\color{black}{tran_linesTotal}_{l, y, p_tran, v} = \color{black}{tran_linesTotal_MIP}_{l, y, p_tran, v}
$$

$$
\forall{ l, y, p_tran, v}  ~ | ~ ( \color{black}{tran_usedTech}_{l, y, p_tran, v} \wedge \color{black}{tran_techParam}_{p_tran, v, mipLines} )
$$

 ### Transport Lines Flow Along Upper Limit
 Ensures lines flow along upper limit.
 
$$
\color{black}{tran_flowAlong}_{t, l, y, p_tran, v} \leq \color{black}{tran_techParam}_{p_tran, v, flowUpperLimit} \cdot \color{black}{tran_linesTotal}_{l, y, p_tran, v}
$$

$$
\forall{ t, l, y, p_tran, v}  ~ | ~\color{black}{tran_usedTech}_{l, y, p_tran, v}
$$

 ### Transport Lines Flow Against Upper Limit
 Ensures lines flow against upper limit.
 
$$
\color{black}{tran_flowAgainst}_{t, l, y, p_tran, v} \leq \color{black}{tran_techParam}_{p_tran, v, flowUpperLimit} \cdot \color{black}{tran_linesTotal}_{l, y, p_tran, v}
$$

$$
\forall{ t, l, y, p_tran, v}  ~ | ~\color{black}{tran_usedTech}_{l, y, p_tran, v}
$$

 ### Transport DC optimal flow cycle flows
 Optimal flow cycles.
 
 ### Transport DC optimal flow angle flows
 Angle flows.
 
