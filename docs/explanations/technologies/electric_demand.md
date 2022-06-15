---
title: "Electricity demand"
lang: en-US
---

# Electricity demand

Demand is a crucial component in the design of energy systems. Electricity demand is the driver for energy generation and is a key input parameter in energy system optimization models. 
In REMix, the major constraint to the optimization is the energy balance which enforces the supply to meet demand at every time step in every modelled region. Thus, electrictiy demand is a main *sink* in this energy balance and it has to be specified for every region and every time step.

## Modelling in REMix
Demand is modelled in REMix as a source-sink technology. This is declared in the **set_sourcesink_techs.dat** input file. 
Demand is represented as a time series with **negative** values as it is the sink to the system. 
*Electricity* demand is specified by using the combination of source-sink technology, *Demand* and the commodity, *Electricity*. Thus the commodity *Electricity* has to be declared in the **set_commodities.dat** file.
This representation is for flexibility and allows easy inclusions of demand for other energy carriers like heat and fuels.  

## Data 

With the required set declarations, the REMix-specific paramters that are used to define electricity demand are :

1. **sourcesink_config** in sourcesink_config.dat
In this file, the configuration for electricity demand is set up with the following set dependencies: 
- nodesModel : every node *with a demand* should be specified
- years :  all modelled years are specified respectively 
- sourcesink_techs : here it should indicate **Demand**
- commodity :  specify *Electricity* 

| sourcesink_config_parameter | Recommended value |
| ------ | ------ |
| usesFixedProfile | Set to 1 to make sure that electricity demand will be fixed value every time step and not inherited as an upper or lower limit.|

2. **sourcesink_timeSeries** in  sourcesink_timeSeries.dat

As the name suggests, the demand for each time step is specified in this file in a tabular format. For each time series, the sets to be specified are:
- nodesModel : every node *with a demand* should be specified
- years :  all modelled years are specified respectively 
- sourcesink_techs : here it should indicate **Demand**
- commodity :  specify *Electricity* 
- timeModel : all the time steps with a value 

The type of profile i.e. *fixed* as indicated above is specified here again by the sourcesink_timeSeries parameter. 

> Please note again that the demand values should be negative to act like a sink in the energy balance

For more information about the other options available for the parameters , please check out the **technical documentation** on sourcesink_techs .

## Data sources

Typical data sources for electricity demand are :
1. ENTSO-E
