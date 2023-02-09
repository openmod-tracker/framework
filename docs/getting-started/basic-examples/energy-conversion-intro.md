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
| Hydrogen       | Cost                       |   50.000 | €/MWh   |                         |
| Methanation    | Methane production         |  100.000 | MWh/h   |                         |
|                | Hydrogen consumption       |    1.200 | -       | per energy of methane   |
|                | CO<sub>2</sub> consumption |  198.000 | kg/MWh  | per energy of methane   |
|                | Heat production            |    0.200 | -       | per energy of methane   |
|                | Variable operation cost    |    3.000 | €/MWh   | per energy of methane   |
|                | Investment cost            |  400.000 | €/kW    | per prpduction capacity |
| Methane        | Demand profile             |        - | -       |                         |

## Model a single unit

To model a single methanation unit with a capacity of 100 MW in REMix, we will first create an object of the {class}`remix.framework.api.instance.Instance` class:

```python
>>> from remix.framework.api.instance import Instance
>>> import numpy as np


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

>>> m.parameter.sourcesink_config.loc[("R1_data", "2030", "HydrogenImport", "Hydrogen"), "usesUpperSum"] = 1
>>> m.parameter.sourcesink_config.loc[("R1_data", "2030", "CO2Import", "CO2"), "usesUpperSum"] = 1

>>> m.parameter.sourcesink_annualsum.loc[("R1_data", "2030", "HydrogenImport", "Hydrogen"), "upper"] = np.inf
>>> m.parameter.sourcesink_annualsum.loc[("R1_data", "2030", "CO2Import", "CO2"), "upper"] = np.inf

```

```{caution}
You have to make sure to provide the correct names to all columns, otherwise the model cannot work.
```

Next, we can account for the variable cost of production which is linked through the `activity` value.
With our setup, 100 MWh of electrical energy are generated per activity per unit of the methanation.
Since the variable cost given from the table are relative to the production of a single MWh of methane, we have transform this information to make it relative to the production of 100 MWh by multiplying the specific cost with the total production per activity.

```python
>>> m.parameter.accounting_converteractivity.loc[("OMVar", "global", "Methanation", "2030", "Methanegeneration"), "perActivity"] = 3 * 100

```

In a first setup we only want to look at the operation of the methanation and do not investigate investment.
Therefore we only need a couple more settings to finalize our model.
We have to add a `lifeTime` value other than zero, otherwise the converter is not available in the model:

```python
>>> m.parameter.converter_techparam.loc[("Methanation", "2030"), "lifeTime"] = 40

```

A methane-demand time series is specified, which the methanation can provide the energy for.
We can make the converter follow a simple ramp like so:

```python
>>> m.profile.sourcesink_profile.loc[("R1_data", "2030", "Demand", "Methane", "fixed"), ["t0001", "t0002", "t0003", "t0004", "t0005", "t0006"]] = [0, -20, -40, -60, -80, -100]
>>> m.profile.sourcesink_profile.fillna(0, inplace=True)
>>> m.parameter.sourcesink_config.loc[("R1_data", "2030", "Demand", "Methane"), "usesFixedProfile"] = 1

```

Finally, the indicator accounting defines which indicators are part of the objective function and whether the objective should be minimized or maximized.
We can also set the ending time step to 6 here, since we only provided demand data for 6 time steps.
The `indicatorbounds` for the `SystemCost` indicator is `-1`, which indicates that we want to run a minimization.

```python
>>> m.parameter.accounting_perindicator.loc[("SystemCost", "OMVar", "global", "2030"), "perIndicator"] = 1
>>> m.parameter.accounting_perindicator.loc[("SystemCost", "FuelCost", "global", "2030"), "perIndicator"] = 1
>>> m.parameter.accounting_indicatorbounds.loc[("global", "horizon", "SystemCost"), "obj"] = -1
>>> m.set.yearssel = ["2030"]

>>> m.datadir = "methanation-model-single-unit"
>>> m.write()
>>> ();m.run(timeend=6, read_result=True);()  # +doctest: ELIPSIS
(...)

```

We can check in the results, whether our setup yields the expected outcome.
For example, we can sum the total methane production and check, whether the variable cost of operation of the methanation match the specific cost multiplied by the total production:
We can extract the total production of the methanation for the R1 region from the annual commodity balance:

```python
>>> production_total = m.result["commodity_balance_annual"].loc[("R1_model", "2030", "Methanation", "Methane", "netto"), "value"]
>>> production_total
300.0

```

Then we check, if the total variable cost of operation is equal to the expected value, i.e. `300 * 3 = 900`

```python
>>> m.result["indicator_accounting"].loc[("R1_model", "2030", "OMVar"), "value"]
900.0

```

The next step is to make the same setup but use multiple units of the methanation plant with smaller capacity individually.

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

But where is the difference between the two?

First of all: no difference except inconvienient way of calculating stuff
BUT: MIP converter!!
-> iN MIP converter show the differences between standard converter and MIP converter with single unit
-> then show/explain same approach for multiple units
-> what is the consequence of that?
