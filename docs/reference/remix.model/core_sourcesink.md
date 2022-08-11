---
title: Core sourcesink
lang: en-UK
---
 # core_sourcesink
 The equations in this file describe the sources and sinks in the model.
 ## Input Files
 ### sourcesink_config
 Configuration for sources and sinks with upper, fixed, and lower profiles and with upper, fixed, and lower sums given as bool values.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| usesFixedProfile | Uses fixed profile timeseries | Fixed profile for flows from source / to sink | enum:[0,1] |
| usesLowerProfile | Uses lower profile timeseries | Lower bound profile for flows from source / to sink | enum:[0,1] |
| usesUpperProfile | Uses upper profile timeseries | Upper bound profile for flows from source / to sink | enum:[0,1] |
| usesFixedSum | Uses fixed sum | Fixed annual sum for flows from source / to sink | enum:[0,1] |
| usesLowerSum | Uses lower sum | Lower bound annual sum for flows from source / to sink | enum:[0,1] |
| usesUpperSum | Uses upper sum | Upper bound annual sum for flows from source / to sink | enum:[0,1] |
| scaleFixProfileWithFixSum | Scale fixed profile with sum | Given fixed profile will be preprocessed to fit with given fixed annual sum | enum:[0,1] |
| scaleLowProfileWithLowSum | Scale lower profile with sum | Given lower profile will be preprocessed to fit with given lower annual sum | enum:[0,1] |
| scaleUpProfileWithUpSum | Scale upper profile with sum | Given upper profile will be preprocessed to fit with given upper annual sum | enum:[0,1] |

 ### sourcesink_profile
 Parameter for the source and sink profiles given as either upper, fixed or lower profile.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| fixed | Fixed profile | Fixed value for flows from source / to sink |  |
| lower | Lower profile | Lower bound for flows from source / to sink |  |
| upper | Upper profile | Upper bound for flows from source / to sink |  |

 ### sourcesink_annualSum
 Value for the upper, fixed or lower annual sums for the sources and sinks.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| fixed | Fixed annual sum | Fixed annual sum for flows from source / to sink | excludes:[upper,lower] |
| lower | Lower annual sum | Lower bound annual sum for flows from source / to sink | lessThan:[upper] |
| upper | Upper annual sum | Upper bound annual sum for flows from source / to sink |  |

 ## Aggregation of profiles
 Profiles are rescaled based on the annual sum.
 ## Aggregation of profiles
 Profiles are aggregated based on the mapping from data nodes to model nodes.
 ## Bounding of variables
 Source-sink variables with either a lower, fixed, or upper profile are bounded to their respective profiles given by the input parameters.
 ## Equations
 ### Fixed annual sums for sources and sinks
 Ensures that the sources and sinks with annual sums given as fixed limits are balanced.
 
$$
\displaystyle \sum_{t}\color{black}{sourcesink\_flow}_{t, n, y, sourcesink\_techs, c} = \color{black}{sourcesink\_annualSum}_{n, y, sourcesink\_techs, c, fixed}
$$

$$
\forall{ n, y, sourcesink\_techs, c}  ~ | ~ ( \color{black}{sourcesink\_enabled}_{n, y, sourcesink\_techs, c} \wedge  ( \color{black}{sourcesink\_config}_{n, y, sourcesink\_techs, c, usesFixedSum}  =  1 )  )
$$

 ### Lower annual sums for sources and sinks
 Ensures that the sources and sinks with annual sums given as lower limits are balanced.
 
$$
\displaystyle \sum_{t}\color{black}{sourcesink\_flow}_{t, n, y, sourcesink\_techs, c} \geq \color{black}{sourcesink\_annualSum}_{n, y, sourcesink\_techs, c, lower}
$$

$$
\forall{ n, y, sourcesink\_techs, c}  ~ | ~ ( \color{black}{sourcesink\_enabled}_{n, y, sourcesink\_techs, c} \wedge  ( \color{black}{sourcesink\_config}_{n, y, sourcesink\_techs, c, usesLowerSum}  =  1 )  \wedge  ( \color{black}{sourcesink\_annualSum}_{n, y, sourcesink\_techs, c, lower}  >  - ( INF )  )  )
$$
 
 ### Upper annual sums for sources and sinks
 Ensures that the sources and sinks with annual sums given as upper limits are balanced.
 
$$
\displaystyle \sum_{t}\color{black}{sourcesink\_flow}_{t, n, y, sourcesink\_techs, c} \leq \color{black}{sourcesink\_annualSum}_{n, y, sourcesink\_techs, c, upper}
$$

$$
\forall{ n, y, sourcesink\_techs, c}  ~ | ~ ( \color{black}{sourcesink\_enabled}_{n, y, sourcesink\_techs, c} \wedge  ( \color{black}{sourcesink\_config}_{n, y, sourcesink\_techs, c, usesUpperSum}  =  1 )  \wedge  ( \color{black}{sourcesink\_annualSum}_{n, y, sourcesink\_techs, c, upper}  <  INF )  )
$$
 
