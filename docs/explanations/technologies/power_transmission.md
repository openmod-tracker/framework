---
title: Power transmission
lang: en-UK
---

(remix_explanations_power_transmission)=

# Power transmission in general

In REMix, modeling power transmission networks refers to conducting a linear, steady-state power-flow analysis. In the
simplest case, modeling of power transmission is realized with an economic transshipment approach. Such models are
originally applied to economic transport problems. They are characterized by flow variables that represent the exchange
of a particular commodity between at least two discrete locations. Applying the transshipment approach for power-flow
modeling is sufficient as long as the spatial resolution is low. This means, the topology of a transmission network is
spatially aggregated, e.g. from substation level to country level. Such spatially aggregated models are typically used
to investigate the interactions between electricity markets or national states. From a technological perspective, two
typically considered transmission technologies can be distinguished: 1) Meshed High Voltage Alternating Current (HVAC)
networks and (mostly) point-to-point High Voltage Direct Current (HVDC) power transmission lines.

The follwing flow-chart might help you to decide which modeling approach to use and which parameters to provide:

```{figure} /img/REMix_power_flow.svg
:align: center
Figure: Modeling concept for power flow.
```

## Modeling power transmission in REMix

Actual real-world power transmission systems often consist of both HVAC and HVDC transmission lines. We model these
with REMix using the {ref}`transport module <remix_model_core_transport_label>`. It allows us to:

1. Define the network by connecting nodes (`model regions`) with edges (`transport lines`)
2. Specify power transmission capacities: This could the rather abstract net transfer capacities (NTCs), which are used
   to limit cross-border power exchange between electricity markets.

```{tip}
This is already sufficient to use the transshipment approach and thus, to model power flows in HVDC lines or in
spatially strongly aggregated HVAC systems (e.g., power markets). However, modeling power flows in (roughly aggregated)
electricity transmission networks with a transshipment approach is only sufficient if the magnitude and distribution of
power flows can be fully controlled.

For further explanations on the concept of the transshipment approach, please refer to the
{ref}`general energy transport explanations <remix_explanations_energy_transport>`.
```

In case of spatially resolved HVAC grids, the power transmission capacities should rather represent the grid transfer
capabilities (GTCs), a physical quantity derived form the maximal current that a transmission line is able to conduct.
Besides, additional constraints become necessary. Therefore, REMix is able to:

3. Perform a linear optimal power-flow (LOPF), which is also usually referred to applying DC-power flow constraints.
   LOPF summarizes modeling approaches, where the distribution of active power flows is defined by distribution factors.
   These factors are not part of the optimization. They are usually pre-processed either by a linearization of
   pre-executed AC power-flow simulations or based on electrical properties of the transmission lines. Accordingly you
   may provide additional technical parameters, such as the reactance per distance for specified transmission
   technologies (i.e., conductor types).

(remix_explanations_powerflow)=

## Additional power-flow contraints

For performing a LOPF with DC-power flow contraints, we have to provide the reactance of each line. In
**transport_reactPerDistance.dat** we indicate the specific reactance per distance for which the typical unit of
Ohms/km.

Furthermore, it is necessary to specify **transport_gridSegments.dat**, where we indicate for which gridSegment we want
to perform consider the LOPF by setting **useDCopf** to 1. In **transport_linesParam.dat** the **circuits** indicate
the number of electrical circuits used for the LOPF.
