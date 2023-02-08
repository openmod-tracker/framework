---
title: "Simple Energy Conversion"
lang: en-US
---

# Simple Energy Conversion

In this section you learn how the converter component of REMix is working at the example of a methantion plant.
We will show the flexibilty the modeler has when using REMix to model energy conversion units.
There will be different approaches, that produce the same outcome but have implrications and restrictions to your model.

## Introduction

This example will build a methanation unit, which takes hydrogen and carbon dioxide as inputs.
It produces heat and methane (and water, which will have no further consideration in this example) as shown in the figure below.

```{figure} /img/REMix_Methanation.svg
:align: center
Figure: Schema of a methanation plant.
```

The technical data for the methanation is listed in the table below.
Assuming a simplified and ideal process without by-products, incomplete chemical reactions or heat losses to the environment, the reaction energy balance and stoichiometry provide the energy and mass conversion data.
Per MWh of methane produced, 1.2 MWh hydrogen and 198 kg CO<sub>2</sub> are consumed.
Furthermore, about 0.2 MWh of heat are produced.
We will assume a simple demand profile with a couple of demand values.

| Component      | Parameter                  |    Value | Unit    | Comment                 |
|:-------------- |:-------------------------- | --------:|:------- |:----------------------- |
| Hydrogen       | Cost                       |    1.000 | €/MWh   |                         |
| CO<sub>2</sub> | Cost                       |    0.360 | €/kg    |                         |
| Methanation    | Methane production         |  100.000 | MWh/h   |                         |
|                | Hydrogen consumption       |    1.200 | -       | per energy of methane   |
|                | CO<sub>2</sub> consumption |  198.000 | kg/MWh  | per energy of methane   |
|                | Heat production            |    0.200 | -       | per energy of methane   |
|                | Variable operation cost    |          | €/MWh   | per energy of methane   |
|                | Investment cost            |          | €/MW    | per methane production  |
| Methane        | Demand profile             |        - | -       |                         |

## Model a single unit

To model a single methanation unit with a capacity of 100 MW in REMix, we will first create an object of the {class}`remix.framework.api.instance.Instance` class:

```python
>>> from remix.framework.api.instance import Instance


>>> m = Instance()

```

The next step is to create a model data - model node lookup table.
This is called `aggregatenodesmodel`. We will call our data node `"R1_data"` and out model node `"R1_model"`.

```python
>>> m.map.aggregatenodesmodel.loc[("R1_data", "R1_model"), ""] = ""

```

```{tip}
The `aggregatenodesmodel` is a lookup for data regions with model regions.
If you want to have a less detailed spatial representation of your mathematical model compared to the data model, the `aggregatenodesmodel` will define which model nodes are aggregations of which data nodes.
We introduce the usage of that in a later example.
```

To model the methanation unit, we can begin with the sources, i.e. hydrogen and CO<sub>2</sub>.
To create them, we can simply add the necessary information from the datatable to our Instance object.
These are the marginal cost for buying both commodities:

```python
>>> m.parameter.accounting_sourcesinkflow.loc[("FuelCost", "global", "2030", "HydrogenImport", "Hydrogen"), "perFlow"] = 0.01
>>> m.parameter.accounting_sourcesinkflow.loc[("FuelCost", "global", "2030", "CO2Import", "CO2"), "perFlow"] = 0.01

```

The next step is to add the conversion unit.
We do that by specifying the amount of units available, which will be a single unit initially:

```python
>>> m.parameter.converter_capacityparam.loc[("R1_data", "2030", "Methanation"), "unitsBuild"] = 1

```

With the unit in place, the information on consumption and production of commodities linked to a specific activity of the unit is added.
From our datatable we can see, that our unit should produce 100 MW of methane as output.
As inputs 198 kg CO<sub>2</sub> per MW of methane and 1.2 MW of hydrogen per MW of methane are required.
Both, production and consumption data need to be specified in absolute values and are called `coefficient`:

```python
>>> m.parameter.converter_coefficient.loc[("Methanation", "2030", "Methanegeneration", "Methane"), "coefficient"] = 100
>>> m.parameter.converter_coefficient.loc[("Methanation", "2030", "Methanegeneration", "Hydrogen"), "coefficient"] = -120
>>> m.parameter.converter_coefficient.loc[("Methanation", "2030", "Methanegeneration", "CO2"), "coefficient"] = -198 * 100

```

```{caution}
You have to make sure to provide the correct names to the tech (`"Methanation"`) and the commodities.
```



Same things to consider as above, but then link to unit commitment/mip converters.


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