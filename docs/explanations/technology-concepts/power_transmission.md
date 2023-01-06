---
title: Power transmission
lang: en-UK
---

# Power transmission in general

In REMix, modeling power transmission networks refers to conducting a linear, steady-state power-flow analysis. In the simplest case, modeling of power transmission is realized with an economic transshipment approach. Such models are originally applied to economic transport problems. They are characterized by flow variables that represent the exchange of a particular commodity between at least two discrete locations. Applying the transshipment approach for power-flow modeling is sufficient as long as the spatial resolution is low. This means, the topology of a transmission network is spatially aggregated, e.g. from substation level to country level. Such spatially aggregated models are typically used to investigate the interactions between electricity markets or national states.
From a technological perspective, two typically considered transmission technologies can be distinguished: 1) Meshed High Voltage Alternating Current (HVAC) networks and (mostly) point-to-point High Voltage Direct Current (HVDC) power transmission lines.

```{figure} /img/REMix_power_flow.svg
:align: center
Figure: Modeling concept for power flow.
```

## Modeling power transmission in REMix

Actual real-world power transmission systems often consist of both HVAC and
HVDC transmission lines. We model these with REMix using the
{ref}`transport module <remix_model_core_transport_label>`. It allows us to:

1) Define the network by connecting nodes with edges (aka links)
2) Specify power transmission capacities: This could the rather abstract net
   transfer capacities (NTCs), which are used to limit cross-border power
   exchange between electricity markets.

This is already sufficient to use the transshipment approach and thus, to model power flows in HVDC lines or in spatially strongly aggregated HVAC systems (e.g., power markets). However, modeling power flows in (roughly aggregated) electricity transmission networks with a transshipment approach is only sufficient if the magnitude and distribution of power flows can be fully controlled. This is not the case in spatially resolved HVAC grids and thus, the power transmission capacities should rather represent the grid transfer capabilities (GTCs), a physical quantity derived form the maximal current that a transmission line is able to conduct. Besides, additional constraints become necessary. Therefore, REMix is able to:

3) Perform a linear optimal power-flow (LOPF), which is also usually referred to applying DC-power flow constraints. LOPF summarizes modeling approaches, where the distribution of active power flows is defined by distribution factors. These factors are not part of the optimization. They are usually pre-processed either by a linearization of pre-executed AC power-flow simulations or based on electrical properties of the transmission lines. Accordingly you may provide additional technical parameters, such as the reactance per distance for specified transmission technologies (i.e., conductor types)

## Data

In the following, we describe the setup of a model that represents the markets of the so-called CWE-countries (Central Western Europe), which are coupled to each other. Accordingly, we are dealing with a strongly spatially aggregated network for which using the simple transhipment approach is sufficient (at first glance).

### General sets
Modeling power transmission only makes sense for multi-regional models. Therefore, we need to define at least two nodesData and nodesModel

**set_nodesData.dat**
Example: Germany, France, Belgium, Netherlands, Louxembourg

With regard to nodesModel, we may want to aggregate Louxembourg to Germany, whereas the rest of the states is mapped 1:1 from nodesData to nodesModel.

**set_nodesModel.dat**
Example: GerLux, France, Belgium, Netherlands, Louxembourg

To indicate the intended aggregation the mapping has to be explicitely provided.

**map_accNodes.dat**
Example: Germany.GerLux, France.France, Belgium.Belgium, Louxemburg.GerLux, Netherlands.Netherlands

### Transport

Now we are creating a network, which may consist of several sub-networks or sub-transmission systems. However, at least we define one grid segment

**set_gridSegments.dat**
Example: CWE

The connections for power transmission are finally provided with linksData (the aggregation according to map_accNodes.dat will be automatically performed which is why we do not need to exogenously provide linksModel).

**set_linksData.dat**
Example: GER-FR, GER-NL, GER-BE, FR-BE, FR-LU, BE-NL, BE-LU

Having both nodesData and linksData defined, we can define the network. Therefore, we make sure that each link exactly connects two nodes.

**transport_linkStartEnd.dat**

| transport_linkStartEnd_parameter | Example |
| ------ | ------ |
| start | Set to 1, if the direction of a dedicated transmission line is so that it starts at the dedicated node.  |
| end | Set to 1, if the direction of a dedicated transmission line is so that it ends at the dedicated node.  |


For modeling power transmission we also define at least one technology. (Opposed to this example, in tutorial 5 the technology is defined as "HVDC".)

**set_transport_techs.dat**
Example: cross_border_lines

Each of the lines may have a length provided with **transport_distanceParam.dat**. However, for our purpose, where we do not model physical lines, this is not of relevant.

Next, we define the technology's features.

**transport_techParam.dat**

| transport_techParam_parameter | Example |
| ------ | ------ |
| lifeTime           | Set to 30 to indicate a technical life time of the lines for calculating decommissioning. |
| freeDecom          | Set to 0 to disable decommissioning of the lines before the end of the technical life time. |
| mipLines           | Set to 0 to allow any value for capacity expansion the lines of this technology |
| flowUnidirectional | Set to 0 to allow bi-directional power flows |
| flowLowerLimit     | Set to 0 to allow power flows becoming 0 |
| flowUpperLimit     | Set to 0.9 to consider a security margin for the maximal power exchange |

After providing information on the technology, we specify the parameters of each individual line.

**transport_linesParam.dat**
| transport_linesParam | Example |
| ------ | ------ |
| linesLowerLimit | Set to the NTC published by ENTSO-E to indicate the intially possible power exchange|
| linesBuild      | Do not provide this parameter to indicate that it is equal to linesLowerLimit |
| linesUpperLimit | Set to 15 to allow a maximal capacity expansion for each line up to 15 GW |
| linesDelta      | Do not provide this parameter to indicate any delta |
| noExpansion     | Set to 1, if you like to enable capacity expansion for the dedicated line |
| circuits        | Do not provide this parameter since it is not needed for simple transport models |


## Additional power-flow contraints
For performing a LOPF with DC-power flow contraints, we have to provide the reactance of each line. In **transport_reactPerDistance.dat** we indicate the specific reactance per distance for which the typical unit of Ohms/km.

Furthermore, it is necessary to specify **transport_gridSegments.dat**, where we indicate for which gridSegment we want to perform consider the LOPF by setting **useDCopf** to 1. In **transport_linesParam.dat** the **circuits** indicate the number of electrical circuits used for the LOPF.

The follwing flow-chart might help you to decide which modeling approach to use and which parameters to provide:

```{figure} /img/old_files/explanation_power-flow.jpg
:align: center
Figure: Overview on transport concept in REMix.
```
