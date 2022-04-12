---
title: "Tutorial 4: Storage technologies for integration of renewable energy sources"
lang: en-UK
---

# Tutorial 4: Storage technologies for integration of renewable energy sources

In the previous Tutorial 3 you learned how to add renewable energies into the system and analysed the two weeks with the highest and lowest renewable generation. The feed-in from renewable energies was mainly limited by the feed-in time series. In this tutorial we have a closer look at storage technologies and at how to include storages for electrical energy in the model.

## Adding technologies

**Adding storage technologies**

Storage technologies typically consist of two parts: the energy storage itself and the component for charging and discharging the storage. Similarly, in REMix, the storage technologies are also built using two different components. A converter for charging and discharging, and a storage reservoir to store the chosen commodity.

_The charging/discharging unit_

To model the charging/discharging unit (i.e. the conversion of electricity to electricity stored in a chemical form such as lithium-ions) the same concept can be used as the one for the converters considered for conventional power plants.
In contrast to the previous modelling of converter units, a reversible activity should now be modelled, where charging and discharging of a lithium-ion battery can be carried out with the same power unit. Therefore, both these activities should be included and coefficients should be added to model the corresponding losses. For other technologies, such as hydroelectric power plants, we can use two different converters for charging and discharging to better represent the real-world difference between the turbine and optional pumps which can also have different rated powers.

_The storage reservoir_

The storage features are always connected to a node and to a commodity combination and allow to freely store the connected commodity up to the rated capacity of the storage reservoir. Like for converters, to account for storage in the system we need to associate the storage units with a commodity and a rated capacity. In the model, storage techonologies and converter technologies have the same name to make it easier to represent them as the same technology.

::: tip
Like for converters, storage technologies can be quickly disabled by setting the unitsUpperLimit to 0
:::

At the end of this tutorial you should be able to carry out different hands-on tasks, which range from analysing the effects of the integration of storage in the system, to adding different storage technologies to analysing the cost sensitivities of storage reservoirs.

In Tutorial 5 you will understand how to include the transport of commodities between model regions.
