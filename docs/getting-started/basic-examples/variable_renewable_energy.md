---
title: "Variable Renewable Energy Sources"
lang: en-US
---

# Variable Renewable Energy (VRE) Sources

## VRE background

Output from variable renewable energy (VRE) power plants is based on time-varying input.
Examples for VRE technologies are photovoltaic power plants, onshore and offshore wind turbines as well as run-of-river power plants.

## VRE modeling in REMix

```{figure} /img/REMix_VRE.svg
:align: center
Figure: Modeling concept for VRE.
```

In REMix, VRE technologies are usually represented by converters with electricity as single output commodity (Option 1).
They are a special case because they can be modeled without specifying an input commodity (as we otherwise do for converters as e.g. for conventional power plants).
They can also be modeled as source in REMix (Option 2). This could be a valid option for you if you e.g. have a wind park with given capacity that you do not want to optimize.
On this page, we give an introduction to both modeling options.

We set up a small optimization model with VRE. This means creating an instance and setting cost minimization as objective. We are also creating an exemplary model node "R1_data" in this first step.

```python
from remix.framework.api.instance import Instance

m1 = Instance()
m1.parameter.accounting_indicatorbounds.loc[("global", "horizon", "SystemCost"), "obj"] = -1
m1.map.aggregatenodesmodel.loc[("R1_data", "R1_model"), ""] = ""
```

After this general first step, the path splits up for Option 1 and Option 2.

### Option 1: Modeling VRE as converter with one output commodity only (Electricity)

In the accounting of VRE plants, mainly investment and fixed operations and maintenance costs are relevant, so we are setting these up as model indicators.

```python
m1.parameter.accounting_perindicator.loc[("SystemCost", "Invest", "global", "2030"), "perIndicator"] = 1
m1.parameter.accounting_perindicator.loc[("SystemCost", "OMFix", "global", "2030"), "perIndicator"] = 1
```

The variability of an energy source (e.g. wind) is represented by a normalized profile in high temporal resolution (e.g. hourly).
Each value has to be in the range between 0 and 1 and represents the share of rated capacity of all installed power plants for a specific technology in a specific data node.
This profile represents the respective potential of each renewable energy technology in each time step.

For the sake of conciseness, our VRE profile will only be filled with the first six time steps.

```python
m1.profile.converter_activityprofile.loc[("R1_data", "2030", "WindOnshore", "upper"), ["t0001", "t0002", "t0003", "t0004", "t0005", "t0006"]] = [0.1, 0.35, 0.5, 0.84, 1, 0.46]
m1.profile.converter_activityprofile.fillna(0, inplace=True)
```

Power plant capacities comprise two types of capacities:
(1) existing capacities (exogenous input to optimization) representing the available power plant park in each data node (represented by lower limits).
(2) newly installable capacities on the other hand may be introduced to optimize the capacity of each VRE technology in each node for a specific optimization period (e.g. a year).

For this optimization step, lower and upper limits for capacities are set in order to represent political targets or potential limitations, respectively.

```python
m1.parameter.converter_capacityparam.loc[("R1_data", "2030", "WindOnshore"), ("unitsLowerLimit", "unitsUpperLimit")] = (0, np.inf)
```

Optionally, a reduction factor can be given, reducing the converter activity to e.g. 80% of the rated capacity.
This refers to the total installed capacity (comprising previously available and newly installed capacities minus decommissioned units).
Decommissioning of VRE power plants is accounted for by vintage years ("2030" in the example).

```python
m1.parameter.converter_coefficient.loc[("WindOnshore", "2030", "Powergeneration", "Electricity"), ("coefficient")] = 1
```

For the cost calculation of VRE power plant expansion, additional parameters have to be given.
These comprise lifetime used for vintaging, specific investment per installed capacity, economic amortization time, the technology-specific interest rate and fixed operation and maintenance costs. We do not need to set an upper limit for the activity of a VRE technology, because we set an activity profile already (it will be set to "1" by the Instance class anyway, without effect in this case).

```python
m1.parameter.converter_techparam.loc[("WindOnshore", "2030"), ("lifeTime", "freeDecom")] = (25, 1)
m1.parameter.accounting_converterunits.loc[("Invest", "R1_data", "WindOnshore", "2030"), ("perUnitBuild", "perUnitDecom", "amorTime", "interest", "useAnnuity")] = (30000, 300, 25, 0.06, 1)
m1.parameter.accounting_converterunits.loc[("OMFix", "R1_data", "WindOnshore", "2030"), ("perUnitTotal")] = 80
```

It is common in energy system modeling that amortization time and anticipated lifetime of a technology are assumed to be equal (here: 25 years).
With "freeDecom", we can specify whether the technology with the given vintage year (=year of construction) can be decommissioned before the end of its lifetime.
"useAnnuity" is used to turn depreciation in the model for the technology on ("1") or off ("0").

Because through the activity of the WindOnshore technology, the commodity "Electricity" is in the system.
Therefore, a sink is needed. Pay attention that for sinks (as for flows outside of the system boundaries in general) a negative sign (`-`) is needed.

```python
m1.profile.sourcesink_profile.loc[
    ("R1_data", "2030", "Demand", "Electricity", "fixed"),
    ["t0001", "t0002", "t0003", "t0004", "t0005", "t0006"],
] = [-n * 20 for n in [0.23, 0.12, 1, 0.38, 0.69, 0.72]]
m1.profile.sourcesink_profile.fillna(0, inplace=True)
m1.parameter.sourcesink_config.loc[
    ("R1_data", "2030", "Demand", "Electricity"), ("usesFixedProfile")
] = 1
```

We are only running the first six time steps, because our VRE time series only has the first six time steps filled anyway.
Two more things we need to do before the model is executable is (1) defining the years for which we want to run the optimization, and (2) setting the directory in which to write the model data.

```python
m1.set.add(["2030"], "yearssel")
m1.datadir = "vre_model_option1"
m1.write(fileformat="dat")
m1.run(timeend=6)
```

### Curtailment of wind power plants (only with Option 1)

Curtailment can be considered in REMix by including a fixed activity profile for the converter technologies instead of an upper limit.
Each technology has two activities assigned to it, one that produces electricity and one that represents curtailment.
For the "Curtailment" activity, we set that a maximum of 20 % of generation can be curtailed (="Electricity_curtailed") at any time step, the rest will "Electricity".
We now have two activities "Powergeneration" and "Curtailment" defined for the WindOnshore technology.
Either one of them can be used in any one time step or any linear combination of both.
That means, e.g., for a generation of 95 % "Electricity" and 5 % "Electricity_curtailed", the activity "Powergeneration" would be used 75 %, and the activity "Curtailment" 25 %.

```python
m1.parameter.converter_coefficient.loc[("WindOnshore", "2030", "Curtailment", "Electricity"), ("coefficient")] = 0.8
m1.parameter.converter_coefficient.loc[("WindOnshore", "2030", "Curtailment", "Electricity_curtailed"), ("coefficient")] = 0.2
```

We also need a sink for "Electricity_curtailed".
We do not intend to limit curtailment further than the 20 % maximum set above, so we set a lower sum of minus infinity.

```python
m1.parameter.sourcesink_annualsum.loc[
    ("R1_data", "2030", "Curtailment", "Electricity_curtailed"), "lower"
] = -np.inf
m1.parameter.sourcesink_config.loc[
    ("R1_data", "2030", "Curtailment", "Electricity_curtailed"), ("usesLowerSum")
] = 1
```

```python
m1.datadir = "vre_model_option1_curtailment"
m1.write(fileformat="dat")
m1.run(resultfile="vre_model_option1_curtailment", timeend=6)
```

### Option 2: Modeling VRE as source

Besides this first and usually implemented option, it is also possible to model renewables as source in REMix.
We need to set an upper profile to do that, which we can derive from the `converter_activityprofile` from above.

As `sourcesink_profile` we can use the normalized `converter_activityprofile` from above and multiply it with the wind park capacity `cap_wind`.

```python
m2 = Instance()
m2.parameter.accounting_indicatorbounds.loc[("global", "horizon", "SystemCost"), "obj"] = -1
m2.map.aggregatenodesmodel.loc[("R1_data", "R1_model"), ""] = ""

cap_wind = 60  # MW
m2.profile.sourcesink_profile.loc[("R1_data", "2030", "Demand", "WindOnshore", "upper"), ["t0001", "t0002", "t0003", "t0004", "t0005", "t0006"]] = [n * cap_wind for n in [0.1, 0.35, 0.5, 0.84, 1, 0.46]]
m2.profile.sourcesink_profile.fillna(0, inplace=True)
m2.parameter.sourcesink_config.loc[("R1_data", "2030", "WindOnshore", "Electricity"), ("usesUpperProfile")] = 1
m2.profile.sourcesink_profile
```

We do not need a `sourcesink_annualsum` in this case, because the upper limit of electricity produced by wind turbines is already set through the `sourcesink_profile`.
What we do need, is a sink for the model to run as intended.
We are just taking the same as for m1.

```python
m2.profile.sourcesink_profile.loc[("R1_data", "2030", "Demand", "Electricity", "fixed"), ["t0001", "t0002", "t0003", "t0004", "t0005", "t0006"]] = [n * 200 for n in [0.23, 0.12, 1, 0.38, 0.69, 0.72]]
m2.profile.sourcesink_profile.fillna(0, inplace=True)
m2.parameter.sourcesink_config.loc[("R1_data", "2030", "Demand", "Electricity"), ("usesFixedProfile")] = 1
```

Then we can run the optimization for option 2.

```python
m2.set.add(["2030"], "yearssel")
m2.datadir = "vre_model_option2"
m2.write(fileformat="dat")
m2.run(resultfile="vre_model_option2", timeend=6)
```

## Data

The variability of wind and PV energy sources can be modeled in REMix as a combination of {ref}`source  <remix_model_core_sourcesink_label>`, {ref}`converter <remix_model_core_converter_label>` and {ref}`commodity <remix_model_sets_label>`.

### Commodities

In order for the power plants to produce electricity, this commodity needs to be specified as a set.
Also a commodity can be defined that represents the curtailed electricity. Using the Instance class of REMix, these sets are automatically written from all commodities used in the model.

**set_commodities.dat**

Example: Electricity, Electricity_curtailed

### Converter

The converter represents the VRE power plant, e.g. an onshore wind power plant.
It produces electricity with a given activity profile.
First, the converter has to defined in the file *set_converter_techs.dat*.

#### Sets

**set_converter_techs.dat**

Example: WindOnshore

Secondly, activities have to be specified in the file *set_activities.dat*.

**set_activities.dat**

Example: Powergeneration (mode in which a converter produces electricity), Curtailment (mode in which the electricity is curtailed)

**set_yearssel.dat**

Example: 2030

The set for "yearssel" is special with regard to that it needs to be manually set even when using the Instance class of REMix, otherwise the model won't run.
It includes all years for which the optimization is supposed to run.

#### Parameters

The coefficient parameter has two functions.
It maps a converter technology to an activity, a year and a commodity.
E.g. the *converter* WindOnshore produces the *commodity* Electricity in the *year* 2030 via the *activity* Powergeneration.

Secondly, it defines if the specified commodity is consumed (value < 0) or produced (value > 0) and at how much of the commodity per unit of activity.
In our example of an onshore wind turbine, the activity coefficient can be set to 1 (or anything), since the potential of the power plants is already repesented with the activity profile (there are alternative ways of modeling as shown above).

**converter_coefficient.dat**

| converter_coefficient_parameter | Example value | Explanation |
| ------ | ------ | ------ |
| coefficient | 1 | Set the coefficient for WindOnshore for Electricity for the activity "Powergeneration" to 1. You can define a second activity"Curtailment" and set the coefficients for Electricity to 0.8 and Electricity_curtailed to 0.2. |

**converter_capacityParam.dat**

The capacity parameter specifies the boundaries for the converter capacity expansion. The following sets have to be given:

- nodesModel: every node with the given *converter* should be specified
- years: each year for which the *converter* capacity should be optimized
- converter_techs: Set name of the *converter* technology

| converter_capacity_parameter | Example value | Explanation |
| ------ | ------ | ------ |
| unitsLowerLimit | 0 | Set to 0 to indicate that a minimum of zero onshore wind turbine units can be available in this region. This means that no previously built capacities are available. |
| unitsUpperLimit | 5 | Set to 5 to indicate that a maximum of five onshore wind turbine units can be available in this region. |

In order to exogenously give a fixed park of VRE capacities set unitsLowerLimit exactly to unitsUpperLimit.

**converter_activityProfile.dat**

- nodesModel: every node with the given *converter* should be specified
- converter_techs: set name of the *converter* technology
- years: each year for which the *converter* capacity should be optimized
- profileType: must be one of 'lower', 'upper' and 'fixed'.

| converter_activityProfile | Recommended value | Explanation |
| ------ | ------ | ------ |
| t0001 | Value between 0 and 1 | Value of the normalized profile for generating electricity from the converter technology in time step 1. |
| t0002 | Value between 0 and 1 | Value of the normalized profile for generating electricity from the converter technology in time step 2. |
| ... | ... | ... |

                                              t0001     t0002    ...
    Albania . HydroRunOfRiver . 2050 . fixed -1.955    -1.896    ...

**converter_techParam.dat**

Technical parameters for every converter technology in the given year. The following sets have to be given:

- converter_techs: set name of the *converter* technology
- vintage: year when *converter* capacity is built

| converter_techParameter | Example value | Explanation |
| ----------------------- | ------------- | ----------- |
| activityUpperLimit      |        0      | Limits the activity of the *converter* technology in the given year to values above the given value. Can be used e.g. for must-run technologies. |
| activityUpperLimit      |        1      | Limits the activity of the *converter* technology in the given year to values below the given value. |
| lifeTime                |       25      | Technical lifetime in years of a converter unit. Used for vintaging. |

### Accounting

In the accounting module, the costs of the power plant are calculated.
For VRE power plants, mainly investment and fixed operations and maintenance (OMFix) costs are relevant.

**set_indicators.dat**
Examples: CO2, CarbonCost, FuelCost, Invest, OMFix, OMVar

**accounting_converterActivity.dat**

Sets:
- indicator: An accounting indicator as defined in **set_indicators** e.g. Invest or OMFix
- converter_tech: set name of the *converter* technology
- vintage: year when *converter* capacity is built
- activity: set representing the activity modes

| accounting_converterActivity_parameter | Example value | Explanation |
| ------ | ------ | ------ |
| perActivity | 0.001 | Set OMVar per activity for the onshore wind power plant to 0.001 to indicate the cost of using the power plant, i.e. 0.001 M€/GWh. |

**accounting_converterUnits.dat**

Sets:
- indicator: an accounting indicator as defined in **set_indicators** e.g. Invest or OMFix
- converter_tech: set name of a *converter* technology for which accounting should be done
- vintage: year when *converter* capacity is built

| accounting_converterUnits_parameter | Example value | Explanation |
| ------ | ------ | ------ |
| amorTime | 40 | Set to 40 for "Invest" indicator to use an amortization time of 40 years. |
| interest | 0.05 | Set to 0.05 for "Invest" indicator to indicate an interest rate of 5% for the calculation of the annuity factor. |
| perUnitBuild | 1500 | Set to 1500 for "Invest" indicator to specify investment costs of 1500 M€/GW. |
| perUnitTotal | 60 | Set to 60 for "OMFix" indicator to indicate OMFix costs of 60 M€/GW. |
| useAnnuity | 1 | Set to one for "Invest" indicator to indicate that the cost should be calculated as annuities instead of absolute cost. |

**accounting_perIndicator.dat**

| accounting_perIndicator_parameter | Example value | Explanation |
| --------------------------------- | ------------- | ----------- |
| perIndicator                      |       1       | You can link the different cost components, such as investment costs ("Invest"), OMVar, and OMFix, to the total system costs by setting a value of 1 for each. |

## Data sources

...

## Disclaimer

There is a big heterogeneity between the VRE technologies.
For details of VRE modeling refer to {cite}`Scholz_2012, Pfenniger_2016, Staffell_2016`.
The available renewable energy varies on seasonal and daily scales. In order to grasp this variation, (sub-)hourly time series are used to represent discrete historic years of this variability.
Please be aware of limitations of drawing policy-relevant conclusions if not accounting for inter-annual variability {cite}`Collins_2018`.
