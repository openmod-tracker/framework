---
title: Energy transport
lang: en-UK
---

(remix_explanations_energy_transport)=

# Energy transport

Commodity transportation from one region to another is implemented in REMix as lines. Lines are associated with
different parameters such as distance and capacity. In this section, the general approach is described and its
particularities are highlighted.

```{tip}
To model electricity transport networks REMix also offers linear optimal power flow. Under what circumstances you
should apply linear optimal power flow instead of a transshipment model (as explained on this page), head over to
{ref}`this section <remix_explanations_powerflow>`.
```

## General modeling aproach

First, consider a two different model nodes (regions R1 and R2) which have the same commodity and are connected with a
transport line as shown in the figure below.

- The transport line has a specific transport capacity.
- The energy is transported in either direction with the `transport_line_flows`.
- Energy losses (`transport_line_losses`) may occur, e.g. due to voltage transformation, electrical resistance or
  leakage of a pipeline.
- Investments in new lines or decomissioning can be done.
- Marginal cost can be accounted for.

```{figure} /img/REMix_transport_general.svg
:align: center
Figure: Abstract modeling concept for transport.
```

Each transport line can be built from smaller segments as shown in the next figure. Each segment has a specific
distanceType `T` and a respective distance `L`. For example, energy losses can be associated with the with the
`distance` in each segment and the line's `flow`. Or, investment in the capacity of the line can be specific to the
distance of the segments.

```{figure} /img/REMix_transport_segments.svg
:align: center
Figure: Segments of a transport line.
```

```{note}
For very simple and generic transport modeling, which does not take distances between nodes into consideration, it is
possible to define a transport line without segments.
```

Appart from the segments of the line, general line parameters can be specified to characterize the model. These
parameters are mostly related to the line's capacity and the actual flow of energy. For example, distance independent
energy losses per flow or marginal cost per flow in the line. In the following sections, the modeling approach for the
energy losses and the accounting are described in detail.

### Energy losses

The total energy loss {math}`\dot{E}_\text{loss}` of a transport line is the product of the line flow
{math}`\dot{E}_\text{line}` with the total loss coefficient {math}`c_\text{loss}`. The loss coefficient itself consists
of the sum of all coefficients per distance `coefPerDistance` {math}`c_\text{pD}` per line segment (ls) {math}`i`
multiplied with its `distance` {math}`D_i` plus the general loss coefficent `coefPerFlow` of the line
{math}`c_\text{pF}`:

```{math}
c_\text{loss} = \sum_{i \in \text{ls}} \left( c_{\text{pD,}i} \cdot D_i \right) + c_\text{pF}\\
\dot{E}_\text{loss} = |\dot{E}_\text{line}| \cdot c_\text{loss}
```

The figure below illustrates this mathematical formulation:

```{figure} /img/REMix_transport_losses.svg
:align: center
Figure: Illustration of the energy losses of a transport line.
```

The losses are equally distributed to both regions. That means, that the region with the starting point of the
transport line will provide power ({math}`\dot{E}_\text{line,R1}`) to the transport line.

```{math}
\dot{E}_\text{line,R1} = \dot{E}_\text{line} + \frac{|\dot{E}_\text{loss}|}{2}
```

And the ending point of the transport line receives power ({math}`\dot{E}_\text{line,R2}`) from the transport line.

```{math}
\dot{E}_\text{line,R2} = \dot{E}_\text{line} - \frac{|\dot{E}_\text{loss}|}{2}
```

In case of reversed flow direction, the same eqauations apply. The transport line flow {math}`\dot{E}_\text{line}` will
be negative in that case.

````{caution}
If one want to define an efficiency value {math}`\eta_\text{line}` of the transport line (ratio of energy output to
energy input), the value is not easily connected to the provided coefficients, since the coefficients are relative to
the transport line flow, which is not equal to the energy input or output but the mean value of both.

```{math}
\dot{E}_\text{line} = \frac{|\dot{E}_\text{line,R1}| + |\dot{E}_\text{line,R2}|}{2}\\
\eta_\text{line} = \frac{|\dot{E}_\text{line}| - \frac{|\dot{E}_\text{loss}|}
{2}}{|\dot{E}_\text{line}| + \frac{|\dot{E}_\text{loss}|}{2}}
```

For example, consider a total loss coefficient {math}`c_\text{loss}` of 20 % given a transport line flow of 100:

```{math}
\begin{align}
\eta_\text{line} &= \frac{100 - \frac{100 \cdot 0.2}{2}}{100 + \frac{100 \cdot 0.2}{2}}\\
 &= \frac{90}{110}\\
 &= 81.81 \%
\end{align}
```

If you want to specify your total loss coefficient to result in a specific efficiency, e.g. of 80 % (or a total loss of
20 % with respect to the input value), you can calculate that value as follows:

```{math}
\begin{align}
c_\text{loss} &= \frac{2 \cdot \left( 1 - \eta\right)}{1 + \eta}\\
 &= \frac{0.4}{1.8}\\
 &= 22.22 \%
\end{align}
```

````

### Accounting for transport lines

In this section you learn how to apply accounting to transport lines.





## Data (ToDo)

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
