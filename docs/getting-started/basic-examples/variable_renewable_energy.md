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

## Disclaimer

There is a big heterogeneity between the VRE technologies.
For details of VRE modeling refer to {cite}`Scholz_2012, Pfenniger_2016, Staffell_2016`.
The available renewable energy varies on seasonal and daily scales. In order to grasp this variation, (sub-)hourly time series are used to represent discrete historic years of this variability.
Please be aware of limitations of drawing policy-relevant conclusions if not accounting for inter-annual variability {cite}`Collins_2018`.
