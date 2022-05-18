---
title: "Tutorial 3: Renewable energy sources"
lang: en-UK
---

# Tutorial 3: Renewable energy sources

In this tutorial, you will have a closer look at renewable energies and learn how to add renewable energy sources to the model. 
At the end, you will have learned how to find out the average utilisation of different renewable energy technologies and compare their generation to the theoretical possible maximum feed-in.
You will also learn how to analyse the system operation based on running averages in order to find out the week with the highest and lowest renewable feed-in and get a visual impression of the hourly system operation.

## Adding technologies

In REMix a renewable energy technology is a special class of converter technology, which uses an additional feed-in time series compared to the conventional power plants considered in the previous tutorials.


**Adding a converter for renewable energy technologies**

To include wind onshore and PV we add these two technologies to the converters. When a convention unit that runs on variable renewable energy is introduced, the upper profile for the activity needs to be limited to the potential feed-in. This can be done in a similar way to adding an electrical demand profile. The potential feed-in normalised profile describes the maximum activity which can be done per unit of the given power plant. So, for example, ten PV units with 1 GW rated capacity each (as specified by the activity parameter) with an activity profile of 0.24 in hour 11 could produce up to 10 \* 1 GWh/h \* 0.24 = 2.4 GWh/h. Obviously, for the wind onshore and PV converter technologies, we do not need to define any by-product or import for the technology.


::: tip
Converter technologies can be quickly disabled by setting the unitsUpperLimit to 0
:::


At the end of this tutorial you should be able to carry out two hands-on tasks, which involve adding a new technology for wind onshore and analysing the effects of the integration of renewable energies (how the renewable energy share, the carbon emission and the total system costs change with variable renewable technologies).

In Tutorial 4, you will additionally learn how to add storage technologies to better integrate renewable energy sources.
