---
title: Power transmission
lang: en-UK
---

# Power transmission

In REMix, modeling power transmission networks refers to conducting a linear, steady-state power-flow analysis. In the simplest case, modeling of power transmission is realized with an economic transshipment approach. Such models are originally applied to economic transport problems. They are characterized by flow variables that represent the exchange of a particular commodity between at least two discrete locations. Applying the transshipment approach for power-flow modeling is sufficient as long as the spatial resolution is low. This means, the topology of a transmission network is spatially aggregated, e.g. from substation level to country level. Such spatially aggregated models are typically used to investigate the interactions between electricity markets or national states. 
From a technological perspective, two typically considered transmission technologies can be distinguished: 1) Meshed High Voltage Alternating Current (HVAC) networks and (mostly) point-to-point High Voltage Direct Current power transmission lines. 

## Modeling concept

Today, power transmission system consist usually of both HVAC and HVDC transmission. We model these with REMix using the [Transport Module](../../reference/remix.model/core_transport.html) . It allows us to:
1) Define the network by connecting nodes with edges (aka links)
2) Specify power transmission capacities: This could be the physical grid transfer capabilities (GTCs) derived form the maximal current explicit that a transmission line is able to conduct or the rather abstract net transfer capacities (NTCs) which are used to limit cross-border power exchange between electricity markets.

This is already sufficient to use the transshipment approach and thus, to model power flows in HVDC lines or in spatially aggregated HVAC systems. However, modeling power flows in (roughly aggregated) electricity transmission lines with a transshipment approach is only sufficient if the magnitude and distribution of power flows can be fully controlled. This is not the case in spatially resolved HVAC grids and thus, makes the introduction of additional constraints necessary. Therefore, it is possible to
3) perform a linear optimal power-flow (LOPF), which is also often referred to applying DC-power flow constraints and summarizes modeling approaches, where the distribution of active power flows is defined by distribution factors. These factors are not part of the optimization. They are usually pre-processed either by a linearization of pre-executed AC power-flow simulations or based on electrical properties of the transmission lines 

```{figure} ../../img/explanation_power-flow.jpg
:align: center
Figure: Overview on transport concept in REMix.
```

## Best practice setup


With the line corridors defined, we can indicate the technology of each line. In case of tutorial 5 the technology is defined as "HVDC". Next, we define the technology's features such as the commodity used, the losses for the converter stations and per km. Like for converters and storage, to account for transport in the system we need to associate the technology, in this case just one: "HVDC",  with a commodity and a rated capacity. 

::: tip
Like for converters and storage units, a line can be quickly disabled by setting the linesUpperLimit to 0
:::

In REMix it is possible to solve the linear optimal power flow (LOPF) that indicates the power flow on each line and considers the reactance of each line. Therefore, it is necessary to specify the following parameters:

The **gridSegments** are created to group  the links with which we want to run our linear optimal power flow.

The **useDCopf** indicates the use or not of linear optimal power flow for the grid segment.

The **circuits** is a parameter of the line that indicates the number of electrical circuits used for the LOPF.  

The **reactPerDistance** indicates the specific reactance per distance. The typical unit of line capacities is Ohms/km.
