---
title: Gas transmission
lang: en-UK
---

# Gas transport networks

The transport of gas (methane and/or hydrogen) can be modelled similarly to the example for electricity transport described above. There are, however, different kinds of energy needs and losses that occur in gas pipelines compared to power lines. The major difference of gas transport to electricity transport is visualised in the figure below.

```{figure} /img/old_files/tutorial-05_gas-compression.png
:align: center
Figure: Modeling concept for gas transport.
```

The **transportCoefficient** describes the losses in gas transport due to leakage per distance of 1000 km. It is given as share of the overall transported gas flow. A transportCoefficient of -0.0001 results in a loss of 1 MWh/h over a distance of 1000 km with a set coefficient of 1 GWh/h of the pipeline.

**specCompPower** is the specific extra demand for either electricity or gas to power the compressor that maintains the pressure level within the pipeline. These are the variable losses in compression. A specCompPower of -0.000014 results in the need of 14 MW_comp/(1GW_ch*1000km) of compression/compaction power.




# Energy transportation (CONTENT FROM EXPLANATIONS/MODULES)

The energy transportation module serves as the basis for building multi-regional energy system optimization models.

## General concept
## Advanced features

In more complex energy system models we also need to consider transport of commodities between model regions.
In the corresponding Tutorial 5, we look at a simple transportation model for electricity, but also more complex networks such as directional gas grids or linear optimal power flow modelling is possible in REMix.
Commodity transportation from one region to another is implemented in REMix as lines. Lines are associated with different parameters such as distance and capacity.
There is also the possibility to define terrain types ("land", "sea", ...). The transport of commodities is represented as energy flows.
These are usually bidirectional, but can also be defined unidirectional, which is especially of relevance for gas grids or HVDC power lines.
The figure below shows an example of the transport of an arbitrary commodity from one region A to a region B.

```{figure} /img/REMix_figures_gas_transport.svg
:align: center
Figure: Modeling concept for gas transport.
```

## Parameters

There are several parameters that can be defined for the transport of commodities.

**Distance** is the length of the line between two regions, typically in kilometre. Depending on **terrain types**, REMix takes this distance as actual length of the connection (e.g. for terrain type "sea") or makes it slightly longer (e.g. for "land").

The **capacity** of a transport line can be set as a fixed value if lines already exist or an upper limit can be defined for lines to be built by the optimizer. The typical unit of line capacities is GW.

With the **coefPerFlow** the losses of a commodity per flow are defined. For the example of a power line this would be the electrical losses resulting from the transformation process. They are given as a factor of the specified coefficient as a negative value. If the coefficient of power line is defined as 1 GWh/h, a coefPerFlow of -0.014 would translate into losses of 14 MWh/h over that line per flow.

The **coefPerDistance** defines the losses per distance over a transport line. These can be different for different terrain types (e.g. lower for sea cables compared to land lines). For the example of the power line with a coefficient of 1 GWh/h, a coefPerDistance of -0.00004 would result in electrical losses of 40 kWh/h per flow over a distance of 1 kilometre adding up to a loss of abou 24 MWh/h for a line length of 600 km.

## Energy transport networks

### The network corridors

First, we need to set up the connections between the different regions, defining the start and end node (region) of each link and the name of each link. After, we define the lengths and terrain type for each corridor. These connections can be of any commodity, and in the next section we will specify that in this case they are electrical networks.

### Electricity transport network

With the line corridors defined, we can indicate the technology of each line. In case of tutorial 5 the technology is defined as "HVDC". Next, we define the technology's features such as the commodity used, the losses for the converter stations and per km. Like for converters and storage, to account for transport in the system we need to associate the technology, in this case just one: "HVDC",  with a commodity and a rated capacity.

```{tip}
Like for converters and storage units, a line can be quickly disabled by setting the linesUpperLimit to 0
```

In REMix it is possible to solve the linear optimal power flow (LOPF) that indicates the power flow on each line and considers the reactance of each line. Therefore, it is necessary to specify the following parameters:

The **gridSegments** are created to group  the links with which we want to run our linear optimal power flow.

The **useDCopf** indicates the use or not of linear optimal power flow for the grid segment.

The **circuits** is a parameter of the line that indicates the number of electrical circuits used for the LOPF.

The **reactPerDistance** indicates the specific reactance per distance. The typical unit of line capacities is Ohms/km.

### Gas transport networks

The transport of gas (methane and/or hydrogen) can be modelled similarly to the example for electricity transport described above. There are, however, different kinds of energy needs and losses that occur in gas pipelines compared to power lines. The major difference of gas transport to electricity transport is visualised in the figure below.

```{figure} /img/old_files/tutorial-05_gas-compression.png
:align: center
Figure: Modeling concept for gas transport.
```

The **transportCoefficient** describes the losses in gas transport due to leakage per distance of 1000 km. It is given as share of the overall transported gas flow. A transportCoefficient of -0.0001 results in a loss of 1 MWh/h over a distance of 1000 km with a set coefficient of 1 GWh/h of the pipeline.

**specCompPower** is the specific extra demand for either electricity or gas to power the compressor that maintains the pressure level within the pipeline. These are the variable losses in compression. A specCompPower of -0.000014 results in the need of 14 MW_comp/(1GW_ch*1000km) of compression/compaction power.
