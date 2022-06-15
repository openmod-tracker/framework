---
title: "Variable Renewable Energy Sources"
lang: en-US
---

# Variable Renewable Electricity (VRE) Sources 

## VRE background

This page explains renewable energy power plants based on time-varying input, represented by converters in REMix and supply electricity. Technologies comprise photovoltaic power plants, onshore and offshore wind turbines as well as run-of-river power plants. 

Due to the heterogeneity of modeled technologies, we only give an abstract overview. For details of VRE modeling refer to [1-3]. The availability renewable energy varies on seasonal and daily scales. In order to grasp this variation, (sub-)hourly timeseries are used to represent discrete historic years of this variability. Please be aware of limitations of drawing policy-relevant conclusions if not accounting for inter-annual variability [4].

## VRE modeling in REMix

![Overview on VRE modeling in REMix. Note that no sink is explicitly modeled.](../img/explanations_VRE.png)

VRE power plants are represented in MISO by converters. They are a special case because they are modeled with exactly one output commodity (electricity) and no input commodity. 
 
The variability of an energy source (e.g. wind) is represented by a normalized upper limit profile in temporal resolution (e.g. hourly). Each value has to be in the range between 0 and 1 and represents the share of rated capacity of all installed power plants for a specific technology in a specific data node. This profile limits the respective converter activity in each timestep. 

Power plant capacities comprise of two types of capacities: On the one hand, there are already existing capacities (exogenous input to optimization) representing the available power plant park in each data node. On the other hand, lower and upper limits for capacities can be given in order to represent political targets or potential limitations, respectively. 

Optionally a reduction factor can be given, reducing the converter activity to e.g. 80% of the rated capacity. This refers to the total installed capacity comprising previously available and newly installed capacities. Decommissioning of VRE power plants is accounted for by vintage years. 

For the cost calculation of power plant expansion additional parameters have to be given. These comprise lifetime used for vintaging, a general upper limit for the activity, specific investment per installed capacity, economic amortization time, the technology-specific interest rate and fix operation and maintenance costs.

=======
Power plant capacities comprise of two types of capacities: On the one hand, there are already existing capacities (exogenous input to optimization) representing the available power plant park in each data node. On the other hand, lower and upper bounds for capacities can be given in order to represent political targets or potential limitations, respectively. 

Optionally a reduction factor can be given, reducing the converter activity to e.g. 80% of the rated capacity. This refers to the total installed capacity comprising previously available and newly installed capacities. Decommissioning of VRE power plants is accounted for by vintage years. 

### Curtailment
How is curtailment accounted for in MISO?

### Costs of VRE sources
Add description of VRE indicators


[1] Y. Scholz, 2012. Renewable energy based electricity supply at low costs : development of the REMix model and application for Europe. Dissertation. Online: https://elib.uni-stuttgart.de/bitstream/11682/2032/1/thesis_ysdruck.pdf
[2] S. Pfenninger and I. Staffell, 2016. Long-term patterns of European PV output using 30 years of validated hourly reanalysis and satellite data. Energy, 114, 1251–1265. Online: https://dx.doi.org/10.1016/j.energy.2016.08.060
[3] I. Staffell and S. Pfenninger, 2016. Using Bias-Corrected Reanalysis to Simulate Current and Future Wind Power Output. Energy, 114, 1224–1239. Online: https://dx.doi.org/10.1016/j.energy.2016.08.068
[4] S. Collins, P. Deane, B. Ó Gallachóir, S. Pfenninger, I. Staffell. 2018. Impacts of Inter-annual Wind and Solar Variations on the European Power System. Joule, 2(10), 2076-2090. Online: https://doi.org/10.1016/j.joule.2018.06.020