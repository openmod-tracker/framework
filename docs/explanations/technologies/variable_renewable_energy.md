---
title: "Variable Renewable Energy Sources"
lang: en-US
---

# Variable Renewable Electricity (VRE) Sources 

This page explains renewable energy power plants based on variable input that are represented by converters in REMix and supply electricity. 
The most common technologies modeled are solar photovoltaic, wind onshore, wind offshore, and run-of-river power plants. 

![Overview on VRE modeling in REMix. Note that no sink is explicitly modeled.](../img/explanations_VRE.png)

The variability of the energy source (e.g. wind) is represented by a normalized upper limit profile in temporal resolution (e.g. hourly). 
This profile limits the respective converter activity in each timestep. Power plant capacities comprise of two types of capacities: On the one hand, there are already existing capacities (fixed previously to optimization) representing the available power plant park. On the other hand, lower and upper bounds for capacities can be given in order to represent political targets or potential limitations, respectively. 

Variable renewable energy source converters provide only one commodity - electricity. 

## Curtailment
How is curtailment accounted for in MISO?

Optionally a reduction factor can be given, reducing the converter activity to e.g. 80% of the rated capacity. 
[Add description of real world use case]

## Costs of VRE sources
Add description of VRE indicators
