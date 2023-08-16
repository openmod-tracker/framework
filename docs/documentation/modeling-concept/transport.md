---
title: Energy transport
lang: en-US
---

(remix_explanations_energy_transport)=

# Energy transport

## General concept

<<<<<<< HEAD
Commodity transportation from one region to another is implemented in REMix as lines. Lines are associated with
different parameters such as distance and capacity. The transport can be realized uni- or bidirectionally.
The amount of commodity that can be transported at each point in time depends on flow limits and the size of the
transportation unit, which can be pre-existing or newly built. Additionally, losses during the transportation can be
considered. In this section, the general approach is described, and its particularities are highlighted.
=======
Commodity transportation from one region to another is implemented in REMix as lines.
Lines are associated with different parameters such as distance and capacity.
The transport can be realized uni- or bidirectionally.
The amount of commodity that can be transported at each point in time depends on
flow limits and the size of the transporting unit, which can be pre-existing or
newly built.
Additionally, losses during the transportation can be considered.
In this section, the general approach is described and its particularities highlighted.
>>>>>>> dev

```{tip}
To model electricity transport networks REMix also offers linear optimal
power-flow (LOPF).
Under what circumstances you should apply linear optimal power flow instead of a
transshipment model (as explained in the general modeling approach), scroll down
to {ref}`this section <remix_explanations_powerflow>`.
```

## General modeling approach

First, consider a two different model nodes (regions R1 and R2) which have the
same commodity and are connected with a transport line as shown in the figure
below.

- The transport line has a specific transport capacity.
- The energy is transported in either direction with the `transport_flows`.
- Energy losses (`transport_losses`) may occur, e.g. due to voltage
  transformation, electrical resistance or leakage of a pipeline.
- Investments in new lines or decommissioning can be done.
- Marginal cost can be accounted for.

```{figure} /img/REMix_transport_general.svg
:align: center
Figure: Abstract modeling concept for transport.
```

Each transport line can be built from smaller segments as shown in the next
figure.
Each segment has a specific distanceType `T` and a respective distance `L`.
<<<<<<< HEAD
For example, energy losses can be associated with the `distance` in
each segment and the line's `flow`.
=======
For example, energy losses can be associated with the `distance` in each segment
 and the line's `flow`.
>>>>>>> dev
Or, investment in the capacity of the line can be specific to the distance of
the segments.

```{figure} /img/REMix_transport_segments.svg
:align: center
Figure: Segments of a transport line.
```

```{note}
For very simple and generic transport modeling, which does not take distances
between nodes into consideration, it is possible to define a transport line
without segments.
```

Apart from the segments of the line, general line parameters can be specified
to characterize the model.
These parameters are mostly related to the line's capacity and the actual flow
of energy.
For example, distance-independent energy losses per flow or marginal cost per
flow in the line.
In the following sections, the modeling approach for the energy losses and the
accounting are described in detail.

### Energy losses

The total energy loss {math}`\dot{E}_\text{loss}` of a transport line is the
product of the line flow {math}`\dot{E}_\text{line}` with the total loss
coefficient {math}`c_\text{loss}`.
The loss coefficient itself consists of the sum of all coefficients per distance
`coefPerDistance` {math}`c_\text{pD}` per line segment (ls) {math}`i`
multiplied with its `distance` {math}`D_i` plus the general loss coefficient
`coefPerFlow` of the line {math}`c_\text{pF}`:

```{math}
c_\text{loss} = \sum_{i \in \text{ls}} \left( c_{\text{pD,}i} \cdot D_i \right) + c_\text{pF}\\
\dot{E}_\text{loss} = |\dot{E}_\text{line}| \cdot c_\text{loss}
```

The figure below illustrates this mathematical formulation:

```{figure} /img/REMix_transport_losses.svg
:align: center
Figure: Illustration of the energy losses of a transport line.
```

The losses are equally distributed to both regions. That means, that the region
with the starting point of the transport line will provide power
({math}`\dot{E}_\text{line,R1}`) to the transport line.

```{math}
\dot{E}_\text{line,R1} = \dot{E}_\text{line} + \frac{|\dot{E}_\text{loss}|}{2}
```

And the ending point of the transport line receives power
({math}`\dot{E}_\text{line,R2}`) from the transport line.

```{math}
\dot{E}_\text{line,R2} = \dot{E}_\text{line} - \frac{|\dot{E}_\text{loss}|}{2}
```

In case of reversed flow direction, the same equations apply. The transport
line flow {math}`\dot{E}_\text{line}` will be negative in that case.

````{caution}
If one wants to define an efficiency value {math}`\eta_\text{line}` of the
transport line (ratio of energy output to energy input), the value is not easily
connected to the provided coefficients, since the coefficients are relative to
the transport line flow, which is not equal to the energy input or output but
the mean value of both.

```{math}
\dot{E}_\text{line} = \frac{|\dot{E}_\text{line,R1}| + |\dot{E}_\text{line,R2}|}{2}\\
\eta_\text{line} = \frac{|\dot{E}_\text{line}| - \frac{|\dot{E}_\text{loss}|}
{2}}{|\dot{E}_\text{line}| + \frac{|\dot{E}_\text{loss}|}{2}}
```

For example, consider a total loss coefficient {math}`c_\text{loss}` of 20 %
given a transport line flow of 100:

```{math}
\begin{align}
\eta_\text{line} &= \frac{100 - \frac{100 \cdot 0.2}{2}}{100 + \frac{100 \cdot 0.2}{2}}\\
 &= \frac{90}{110}\\
 &= 81.81 \%
\end{align}
```

If you want to specify your total loss coefficient to result in a specific
efficiency, e.g. of 80 % (or a total loss of 20 % with respect to the input
value), you can calculate that value as follows:

```{math}
\begin{align}
c_\text{loss} &= \frac{2 \cdot \left( 1 - \eta\right)}{1 + \eta}\\
 &= \frac{0.4}{1.8}\\
 &= 22.22 \%
\end{align}
```

````

(remix_explanations_powerflow)=

## Modeling electrical power flow in REMix

Actual real-world power transmission systems often consist of both HVAC and HVDC
transmission lines.
To model power flows in HVDC lines or in spatially strongly aggregated HVAC
systems (e.g., power markets) it is usually sufficient to model electrical power
flow with the generic transport model.
Modeling power flows in (roughly aggregated) electricity transmission networks
with that approach is only sufficient if the magnitude and distribution of power
flows can be fully controlled.

In case of spatially resolved HVAC grids, the power transmission capacities
should rather represent the grid transfer capabilities (GTCs), a physical
quantity derived from the maximal current that a transmission line is able to
conduct.
Therefore, additional constraints become necessary and REMix offers to perform
LOPF (Linear Optimal Power Flow):

LOPF summarizes modeling approaches, where the distribution of active power
flows is defined by distribution factors.
These factors are not part of the optimization.
They are usually pre-processed either by a linearization of pre-executed AC
power-flow simulations or based on electrical properties of the transmission
lines.
Accordingly, you may provide additional technical parameters, such as the
reactance per distance for specified transmission technologies (i.e., conductor
types).

The following flow-chart might help you to decide which modeling approach to use
for electrical grid modeling:

```{figure} /img/REMix_power_flow.svg
:align: center
Figure: Modeling concept for power flow.
```
