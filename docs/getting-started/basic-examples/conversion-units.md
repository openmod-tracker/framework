---
title: "A Take on Conversion Units"
lang: en-US
---

# A Take on Conversion Units

In the {ref}`previous section <simple_energy_conversion_intro>` some basics on working with a converter were introduced.
In this section we extend on that and show the differences in modeling multiple converter units versus modeling a single converter unit with the same total output(s).

## Introduction

To make it somewhat interesting, we will model a methanation reactor in this example.
The methanation takes hydrogen and carbon dioxide as inputs and produces heat and methane (and water, which will have no further consideration in this example).

```{figure} /img/REMix_Methanation.svg
:align: center
Figure: Schema of a methanation plant.
```

The technical data for the methanation is listed in the table below.
In a first approach a fixed size of 100.00 MW is given.
Assuming a simplified and ideal process without by-products, incomplete chemical reactions or heat losses to the environment, the reaction energy balance and stoichiometry provide the energy and mass conversion data.
Per MWh of methane produced, 1.2 MWh hydrogen and 198 kg CO<sub>2</sub> are consumed.
Furthermore, about 0.2 MWh of heat are produced.
Moreover, we will again use a simple demand time series for the methane and make cost assumptions for the provision of hydrogen and methane.

| Component      | Parameter                  |    Value | Unit    | Comment                 |
|:-------------- |:-------------------------- | --------:|:------- |:----------------------- |
| Hydrogen       | Cost                       |    0.000 | €/MWh   |                         |
| CO<sub>2</sub> | Cost                       |    0.360 | €/kg    |                         |
| Methanation    | Methane production         |  100.000 | MWh/h   |                         |
|                | Hydrogen consumption       |    1.200 | -       | per energy of methane   |
|                | CO<sub>2</sub> consumption |  198.000 | kg/MWh  | per energy of methane   |
|                | Heat production            |    0.200 | -       | per energy of methane   |
|                | Variable operation cost    |          | €/MWh   | per energy of methane   |
|                | Investment cost            |          | €/MW    | per methane production  |
| Methane        | Demand profile             |        - | -       |                         |

## Multiple units

In large-scale and long-term energy system analysis, it is not common to set the focus on single plants and/or locations.
Usually, a number of model regions is defined, for which the technological data as well as supplies and demands are aggregated.
To model in such scopes, REMix allows to create multiple units of the same converter.
The data to be specified is typically:

- `unitsBuild`: The amount of available units of a converter in a given model region and at a given set year.
- `noExpansion`: Disallow expansion of the amount of units. If its value is set to `1`, the number of units available cannot change in the respective setup.
- `unitsLowerLimit`: If expansion is allowed, this is the minimal amount of units that must be made available.
- `unitsUpperLimit`: If expansion is allowed, this is the maximum amount of units that can be made available.

In the first approach, we are working without expansion, but with a set number of units.
For a first simple example we can create 100 methanation units with a size of 1 MW each:

For the accounting, the variable costs of operation are

```{math}
\dot c = a_\text{t} \cdot i_\text{pa}.
```

Second approach with expansion -> per 1 MW of expansion is easy to apply.


Third approach: Same thing with different number of units, what changes and why?

## Single unit

Same things to consider as above, but then link to unit commitment/mip converters.
