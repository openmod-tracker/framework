---
title: "Simple Energy Conversion"
lang: en-US
---

(simple_energy_conversion_intro)=

# Simple Energy Conversion

There are different ways to model simple energy conversion processes.
We start with a trivial example of a thermal power plant to introduce
the modeling approach of REMix.

## Introduction

Thermal power plants convert a (fossil) fuel into electricity (and CO<sub>2</sub>).
An example is a coal power plant.
In this exemplary plant coal is burned to generate electricity.
At the same time the power plant emits CO<sub>2</sub>.
The figure below shows a possible model implementation of such a plant in REMix.

```{figure} /img/REMix_CoalPP.svg
:align: center
Figure: Schema of a thermal power plant.
```

There are always different ways of modeling specific technologies.
We will strictly follow the approach shown in the figure.
Therefore, the following REMix components are required:

- {ref}`a Source and two Sinks <remix_model_core_sourcesink_label>` and
- {ref}`a Converter <remix_model_core_converter_label>`.

In this example, the power plant will provide electricity following a demand profile.
The fuel to run the plant is imported.
On top of the electricity production, CO<sub>2</sub> is emitted to the atmosphere.
The plant is modeled using the Converter component.
The Converter can be linked with variable operation costs or investment costs, in case a capacity optimization is carried out.
Cost for fuel, and CO<sub>2</sub> emissions can be referenced to the Source and the Sink.

```{tip}
This example shows the usage of a linear model for the power plant.
REMix offers methods to create mixed integer models as well, which can be used, for example, for discrete expansion planning or part-load modeling.
For further information see {ref}`MIP features <explanations_mip_label>`.
```

## Create the REMix model

In this part, the data that is required for modeling thermal power plants is listed and explained for the use case of the coal power plant.
The figure below indicates example data required to set up such a power plant.
Of course, the data here is only one way of modeling an energy conversion, there are various other possibilities of achieving the same result.

Example values for the information shown in the figure are listed in the table below.
The data is subdivided into information on the fuel source, the power plant itself as well as the emissions and the electricity demand.
Since this example focuses on the modeling of the power plant and not on the demand modeling, that section is cut short.

For the fuel we want to make sure it can only be imported.
To prevent exports, a lower flow value of 0.0 GW is selected.
For example in case you have a networked system with transport and do not want to allow selling of fuel this is an important setting.
In this example this constraint is not strictly required, we still introduce it to show how it can be applied.
Importing fuel is connected with marginal cost; marginal cost for the import is stated as well.
On top of that, we know the specific CO<sub>2</sub> emission factor associated with the coal.

For the power-plant model we want to impose efficiency, a maximum capacity for extension and cost related terms, i.e. investment and operational cost.
Also there are options to take amortization and interest rate into account for the economic evaluation.
The cost of emissions is provided as well.

| Component   | Parameter                      |    Value | Unit    | Comment                 |
|:----------- |:------------------------------ | --------:|:------- |:----------------------- |
| Fuel        | Minimum flow value             |    0.000 | GW      | no exports              |
|             | Cost                           |    0.010 | M€/GWh  |                         |
|             | CO<sub>2</sub> emission factor |    0.360 | kt/GWh  |                         |
| Power Plant | Electric efficiency            |   40.000 | %       |                         |
|             | Capacity                       |    5.000 | GW      | relative to electricity |
|             | Availability factor            |   90.000 | %       |                         |
|             | Variable cost                  |   0.0001 | M€/GWh  | relative to electricity |
| Emissions   | Cost                           |    0.060 | M€/kt   |                         |
| Electricity | Demand profile                 |        - | -       |                         |

To model this setup we will make use of the {class}`remix.framework.api.instance.Instance` class.
The figure below includes the accounting for our specific case:

```{figure} /img/REMix_CoalPP_accounting.svg
:align: center
Figure: Schema of thermal power plant implementation in REMix with accounting.
```

We start with the imports and the general setup of a single-region model:

```python
from remix.framework.api.instance import Instance
import numpy as np


m = Instance()
m.map.aggregatenodesmodel.loc[("R1_data", "R1_model"), ""] = ""
```

```{tip}
The `aggregatenodesmodel` is a lookup for data regions with model regions.
If you want to have a less detailed spatial representation of your mathematical model compared to the data model, the `aggregatenodesmodel` will define which model nodes are aggregations of which data nodes.
We introduce the usage of that in a later example.
```

After creating our `Instance` object and adding the data-model lookup, we can add the technology data from the table.
First, we add the lower profile for the fuel import, which sets a lower limit of 0.
Then we can add the cost for the coal imports.
The marginal costs are applied by defining so called `indicators` and the respective value per flow of the commodity.

```python
m.parameter.sourcesink_config.loc[("R1_data", "2030", "FuelImport", "Coal"), "usesLowerProfile"] = 1
m.parameter.accounting_sourcesinkflow.loc[("FuelCost", "global", "2030", "FuelImport", "Coal"), "perFlow"] = 0.01
```

Next, we can create the thermal power plant.
A characteristic feature of REMix is that instead of using single conversion units with variable capacity, it uses multiple units with identical capacities.
This makes fractional units possible in linear modeling.
In mixed-integer expansion modeling, it is however possible to restrict the model to complete units.
All parameters like efficiency, cost etc. are always relative to the production of a single unit in that latter case.

```{note}
ToDo: Reference to detailed explanation of commodity balance and how this is a mathematical model simplification.
```

We begin by specifying the number of converter units available to the model. Since we want a power plant with 5 GW electrical production capacity, we could have a single 5 GW unit, five 1 GW units, half a 10 GW unit or whatever combination leads to our target size. However, since variable cost or investment cost are often relative to the electrical production, we can choose five 1 GW units to make calculation of the parameters simple.

```python
m.parameter.converter_capacityparam.loc[("R1_data", "2030", "CoalPowerPlant"), "unitsBuild"] = 5
m.parameter.converter_coefficient.loc[("CoalPowerPlant", "2030", "Powergeneration", "Electricity"), "coefficient"] = 1
```

```{note}
The connection between the inputs and outputs of the converter units is established by the so called `activity`.
The value of the activtiy is between 0 and 1, where 0 means the units are shut down and 1 means they produce at full load.
For our `Coal Power Plant` we therefore create an activity called `Powergeneration`.
It produces 1 GW of the commodity `Electricity` per unit available (`unitsBuild`) and per `activity`.
```

The efficiency value of the power plant is defined implicitly in REMix.
After specifying the production of electricity with the `coefficient`, we do the same for the consumption of coal and for the production of CO<sub>2</sub>.
The sign of the `coefficient` is negative in case of consumption.
For an efficiency of 40 % the plant needs to consume 2.5 units of coal for every unit of electricity produced.
The CO<sub>2</sub> emissions are linked with the CO<sub>2</sub> emission factor.
Per unit of coal, 0.36 units of CO<sub>2</sub> are emitted.
Since we have to make the definition of the CO<sub>2</sub> emissions relative to the number of units and the activity, {math}`0.36 \cdot 2.5 = 0.9` units of CO<sub>2</sub> are emitted.

```python
m.parameter.converter_coefficient.loc[("CoalPowerPlant", "2030", "Powergeneration", "Coal"), "coefficient"] = -2.5
m.parameter.converter_coefficient.loc[("CoalPowerPlant", "2030", "Powergeneration", "CO2"), "coefficient"] = 0.9
```

Next, we can account for the variable cost of production which is linked through the `activity` value.
With our setup, 1 GWh of electrical energy is generated per activity per unit of the thermal power plant.
Therefore, the value of the variable cost of operation per activity is the same relative to the electricity production.

```python
m.parameter.accounting_converteractivity.loc[("OMVar", "global", "CoalPowerPlant", "2030", "Powergeneration"), "perActivity"] = 0.001
```

We can add the availability factor, which is linked to the activity again.
An availabilty of 90 % means can be specified with the `activityUpperLimit` of the converter.
Also, we have to add a `lifeTime` value other than zero, otherwise the converter is not available in the model.

```python
m.parameter.converter_techparam.loc[("CoalPowerPlant", "2030"), ["activityUpperLimit", "lifeTime"]] = [0.9, 40]
```

The electricity-demand time series needs to be specified and the CO<sub>2</sub> emission constraints have to be set.
It is a very simple ramp here, since the demand model is not of particular interest for this introduction.

```python
m.profile.sourcesink_profile.loc[("R1_data", "2030", "Demand", "Electricity", "fixed"), ["t0001", "t0002", "t0003", "t0004", "t0005", "t0006"]] = [0, -1, -2, -3, -4, -5]
m.profile.sourcesink_profile.fillna(0, inplace=True)
m.parameter.sourcesink_config.loc[("R1_data", "2030", "Demand", "Electricity"), "usesFixedProfile"] = 1
```

We allow for unlimited CO<sub>2</sub> emissions but apply a variable cost to them:

```python
m.parameter.sourcesink_config.loc[("R1_data", "2030", "Emissions", "CO2"), "usesLowerSum"] = 1
m.parameter.sourcesink_annualsum.loc[("R1_data", "2030", "Emissions", "CO2"), "lower"] = -np.inf
m.parameter.accounting_sourcesinkflow.loc[("CO2Cost", "global", "2030", "Emissions", "CO2"), "perFlow"] = 0.06
```

Finally, the indicator accounting defines which indicators are part of the objective function and whether the objective should be minimized or maximized. We can also set the ending time step to 6 here, since we only provided demand data for 6 time steps.
Note that the cost for CO<sub>2</sub> are negative from the setup above, since CO<sub>2</sub> is leaving the system boundaries.
Therefore, the `CO2Cost` indicator is weighted with a negative factor into the indicator `SystemCost`.

```python
m.parameter.accounting_perindicator.loc[("SystemCost", "OMVar", "global", "2030"), "perIndicator"] = 1
m.parameter.accounting_perindicator.loc[("SystemCost", "FuelCost", "global", "2030"), "perIndicator"] = 1
m.parameter.accounting_perindicator.loc[("SystemCost", "CO2Cost", "global", "2030"), "perIndicator"] = -1
m.parameter.accounting_indicatorbounds.loc[("global", "horizon", "SystemCost"), "obj"] = -1

m.write("conversion_model")
m.run(timeend=6)
```

```{note}
In this example, the commodity CO<sub>2</sub> is not used for other purposes than accounting for the emission cost.
Since CO<sub>2</sub> is a model commodity here, it would however be possible to reuse the CO<sub>2</sub> in other processes, for example, for methanation of hydrogen or in carbon capture and storage.
The decision of modeling a component with or without commodities is always a question of your individual modeling requirements.

Therefore, the next subsection presents a different approach to model the same system without introducing CO<sub>2</sub> as a commodity but linking it to coal imports.
```

## A different take on emission modeling

In this section, a second approach of modeling the same system as above with an identical outcome is presented and investigated.

In our first model there was no real need for a CO<sub>2</sub> commodity, since it did not have any other purpose than in the accounting.
This means we introduced more mathematical and modeling complexity than necessary with the additional commodity balance for the CO<sub>2</sub>.
It is possible to keep track of the CO<sub>2</sub> emissions without creating a dedicated commodity for it.
The approach for that is shown in the figure below.


```{figure} /img/REMix_CoalPP_accounting_no_CO2_commodity.svg
:align: center
Figure: Schema of the thermal power plant implementation in REMix without a separate CO2 commodity.
```

To model this, we have to modify our data accordingly.
First, we drop all data we do not need anymore.
These are the emissions caused by the power plant through the converter, the CO<sub>2</sub> emission sink and the associated CO<sub>2</sub> cost with the flow of CO<sub>2</sub> emissions to the sink.

```python
m.parameter.converter_coefficient.drop(("CoalPowerPlant", "2030", "Powergeneration", "CO2"), inplace=True)

m.parameter.sourcesink_annualsum.drop(("R1_data", "2030", "Emissions", "CO2"), inplace=True)
m.parameter.sourcesink_config.drop(("R1_data", "2030", "Emissions", "CO2"), inplace=True)
m.parameter.accounting_sourcesinkflow.drop(("CO2Cost", "global", "2030", "Emissions", "CO2"), inplace=True)
```

Then we can modify the accounting for the `FuelImport` source by adding the associated CO<sub>2</sub> emissions.
The emissions indicator can then be weighted into the SystemCost with the specific cost of the emissions.

```python
m.parameter.accounting_sourcesinkflow.loc[("CO2Emissions", "global", "2030", "FuelImport", "Coal"), "perFlow"] = 0.36
m.parameter.accounting_perindicator.loc[("SystemCost", "CO2Emissions", "global", "2030"), "perIndicator"] = 0.06
```

```{note}
The sign of the cost is positive in this approach.
This is because the flow of fuel to which the emissions are linked to is always directed into the system's boundaries in contrary to the CO<sub>2</sub> emissions leaving it in the first example.
```

```python
m.write("conversion_model_without_CO2_commodity")
m.run(timeend=6)
```

## Notes on the model's data

### Source/Sink

In order for the power plant to be run, fuel needs to be available.
In our case, the coal can be imported from outside the modeling scope (=system boundaries) by implementing a fuel source.

**set_commodities.dat**

Example: Electricity, Coal

**set_sourcesink_techs.dat**

Example: FuelImport

**sourcesink_config.dat**

| sourcesink_config_parameter | Example |
| ------ | ------ |
| usesLowerProfile | Set to 1 to make sure that a fuel cannot be sold outside of the modeling scope, since the default value for the profile will be zero in that case (if no other profile is specified). |
| usesUpperSum |  Set to 1 to indicate the annual amount of fuel that is available. The amount can be specified in sourcesink_annualSum.dat. |

**sourcesink_annualSum.dat**

| sourcesink_annualSum_parameter | Example |
| ------ | ------ |
| upper | Set to _inf_ to indicate that an unlimited annual amount of coal is available. |

### Converter

The Converter represents the thermal power plant, so in our case a coal power plant.
It converts the imported coal to electricity.

**set_converter_techs.dat**

Example: Coal_PP

**set_activities.dat**

Example: Powergen (mode in which a converter produces electricity)

**converter_coefficient.dat**

| converter_coefficient_parameter | Example |
| ------ | ------ |
| coefficient | Set the coefficient for the coal in the "Powergen" mode to -2.5 and the coefficient of electricity to 1 to indicate an efficiency of 40%. |

**converter_capacityParam.dat**

| converter_capacity_parameter | Example |
| ------ | ------ |
| unitsLowerLimit | Set to 2 to indicate that two coal power plant units are already existing. |
| unitsUpperLimit | Set to 5 to indicate that a maximum of five coal power plants can be available in this region. This means that three units can be optimized. |

**converter_techParam.dat**

| converter_tech_parameter | Example |
| ------ | ------ |
| activityUpperLimit | Set to 0.9 to indicate an availability factor of 90% for the coal power plant. |
| lifeTime | Set to 40 to indicate a technical life time of 40 years. |

### Accounting

In the accounting module the costs of the power plant are calculated.
In our case, we can also account for the carbon emissions as indicator here.
(Another option would be to include carbon (=CO<sub>2</sub>) as commodity to be able to use and/or store the emitted CO<sub>2</sub>.)

**set_indicators.dat**

Examples: CO2, CarbonCost, FuelCost, Invest, OMFix, OMVar

**accounting_sourcesinkFlow.dat**

| accounting_sourcesinkFlow_parameter | Example |
| ------ | ------ |
| perFlow | Set to 0.36 for the indicators "CO2" and "FuelImport" to indicate CO<sub>2</sub> emissions of 0.36 kt_CO<sub>2</sub>/GWh for importing coal. Set to 0.01 for the indicators "FuelCost" and "FuelImport" to indicate coal import costs of 0.01 M€/GWh. |

**accounting_converterActivity.dat**

| accounting_converterActivity_parameter | Example |
| ------ | ------ |
| perActivity | Set OMVar per activity for the coal power plant to 0.001 to indicate the cost of using the power plant, i.e. 0.001 M€/GWh. |

**accounting_converterUnits.dat**

| accounting_converterUnits_parameter | Example |
| ------ | ------ |
| perUnitBuild | Set to 1500 for "Invest" indicator to specify investment costs 1500 M€/GW. |
| useAnnuity | Set to 1 for "Invest" indicator to indicate that the cost should be calculated as annuities instead of absolute cost. |
| amorTime | Set to 40 for "Invest" indicator to use an amortization time of 40 years. |
| interest | Set to 0.05 for "Invest" indicator to indicate an interest rate of 5% for the calculation of the annuity factor. |
| perUnitTotal | Set to 60 for "OMFix" indicator to indicate OMFix costs of 60 M€/GW. |

**accounting_perIndicator.dat**

| accounting_perIndicator_parameter | Example |
| ------ | ------ |
| perIndicator | Set CarbonCost for CO<sub>2</sub> emission to 0.06 to indicate a cost of 0.06 M€/kt_CO<sub>2</sub>. Futhermore, you can link the different cost components, such as CO<sub>2</sub> costs, fuel costs, OMVar, and OMFix, to the total system costs by setting a value of 1 for each. |
