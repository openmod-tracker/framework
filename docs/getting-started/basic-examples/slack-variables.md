---
title: "Slack variables"
lang: en-US
---

(slack_variables_label)=

# Slack variables

It is common to have mathematical infeasibilities when building a model.
A way to make it solve although there are infeasibilities is the
introduction of slack variables into a model. We will show how that can be done
in this introductory tutorial.

## Slack as a source

In this example we will show how to use sources to identify when some constraint
is too tight for a system configuration.
The REMix components used in this example are one
{ref}`sink <remix_model_core_sourcesink_label>`, one
{ref}`source <remix_model_core_sourcesink_label>` and a single
{ref}`converter <remix_model_core_converter_label>`.

We set up a single-node cost-minimizing model.
Since we won't allow capacity expansion, there is initially no variables
contributing to the system cost.

```python
>>> from remix.framework.api.instance import Instance
>>> from numpy import Inf
>>> m = Instance()
>>> m.parameter.accounting_indicatorbounds.loc[("global", "horizon", "SystemCost"), "obj"] = -1
>>> m.map.aggregatenodesmodel.loc[("R1_data", "R1_model"), ""] = ""

```

Our model consists of a converter with a fixed activity profile.
It has also a fixed 1 MW capacity and a generation coefficient of 1 MWh per
activity step.

```python
>>> m.profile.converter_activityprofile.loc[("R1_data", "2030", "WindOnshore", "upper"), ["t0001", "t0002", "t0003", "t0004", "t0005", "t0006"]] = [0.1, 0.1, 0.1, 0.1, 0.1, 0.1]
>>> m.profile.converter_activityprofile.fillna(0, inplace=True)
>>> m.parameter.converter_capacityparam.loc[("R1_data", "2030", "WindOnshore"), ("unitsLowerLimit", "unitsUpperLimit")] = (1, 1)
>>> m.parameter.converter_coefficient.loc[("WindOnshore", "2030", "Powergeneration", "Electricity"), ("coefficient")] = 1
>>> m.parameter.converter_techparam.loc[("WindOnshore", "2030"), "lifeTime"] = 10

```

The demand load is also fixed but with an overshot at the second time step.
Under these conditions the model is infeasible as the generation cannot satisfy
the load.
This means that the solver will not try to solve the problem.

```python
>>> m.profile.sourcesink_profile.loc[("R1_data", "2030", "Demand", "Electricity", "fixed"), ["t0001", "t0002", "t0003", "t0004", "t0005", "t0006"],] = [-n for n in [0.1, 0.2, 0.1, 0.1, 0.1, 0.1]]
>>> m.profile.sourcesink_profile.fillna(0, inplace=True)
>>> m.parameter.sourcesink_config.loc[("R1_data", "2030", "Demand", "Electricity"), ("usesFixedProfile")] = 1

```

Sometimes you can be interested in the results of such an infeasible model,
although it is infeasible.
For those cases we suggest including slack variables.
Using a source with infinite upper and 0 lower limits we can make the model
feasible.
In order to avoid slack from interfering with actual optimal solutions we assign
it a cost of significantly higher order of magnitude compared to the rest of the
cost variables.

```python
>>> m.parameter.sourcesink_annualsum.loc[("R1_data", "2030", "Slack", "Electricity"), ("lower", "upper")] = (0, Inf)
>>> m.parameter.sourcesink_config.loc[("R1_data", "2030", "Slack", "Electricity"), ("usesUpperSum", "usesLowerSum")] = (1,1)
>>> m.parameter.accounting_sourcesinkflow.loc[("SlackPenalty", "R1_data", "2030", "Slack", "Electricity"), "perFlow"] = 1
>>> m.parameter.accounting_perindicator.loc[("SystemCost", "SlackPenalty", "global", "2030"), "perIndicator"] = 10000

```

It should be possible to solve this model now.

```python
>>> m.set.add(["2030"], "yearssel")
>>> m.datadir = "slack_model"
>>> m.write(fileformat="dat")
>>> ();m.run(timeend=6, read_result=True);()
(...)

```

If we take a look at the electricity produced by the slack, we see that the
value is consistent with the input difference.

```python
>>> m.result["commodity_balance_annual"].loc[("global", "2030", "Slack", "Electricity", "positive"), "value"]
0.1

```

## Slack as variable indicator

A further example of slack comes when defining constraints for variables in
other modules.
Secured capacity {cite}`Sasanpour2021` is defined in models to ensure that the
built capacity of a system can always satisfy the peak demand.
Such a constraint can easily make the model infeasible.
In such cases slack variables can be very useful.

The REMix components used in this example are two
{ref}`converters <remix_model_core_converter_label>` and a single
{ref}`sink <remix_model_core_sourcesink_label>`.

Unlike the last model, we now will have expansion, so investment variables will
be considered.
For simplicity, we will only consider costs for operation and maintenance.

```python
>>> from numpy import Inf
>>> n = Instance()
>>> n.parameter.accounting_indicatorbounds.loc[("global", "horizon", "SystemCost"), "obj"] = -1
>>> n.parameter.accounting_perindicator.loc[("SystemCost", "OMFix", "global", "2030"), "perIndicator"] = 1
>>> n.map.aggregatenodesmodel.loc[("R1_data", "R1_model"), ""] = ""

```

One part of the model is a variable renewable energy generator.

```python
>>> n.profile.converter_activityprofile.loc[("R1_data", "2030", "VariableGen", "upper"), ["t0001", "t0002", "t0003", "t0004", "t0005", "t0006"]] = [0.1, 0.2, 0.9, 0.2, 0.1, 0.2]
>>> n.profile.converter_activityprofile.fillna(0, inplace=True)
>>> n.parameter.converter_capacityparam.loc[("R1_data", "2030", "VariableGen"), ("unitsLowerLimit", "unitsUpperLimit")] = (0, 10)
>>> n.parameter.converter_coefficient.loc[("VariableGen", "2030", "Powergeneration", "Electricity"), ("coefficient")] = 1
>>> n.parameter.accounting_converterunits.loc[("OMFix", "R1_data", "VariableGen", "2030"), "perUnitBuild"] = 5
>>> n.parameter.converter_techparam.loc[("VariableGen", "2030"), "lifeTime"] = 40

```

We also include a generator that is always available, i.e. dispatchable.
Usually this kind of generator has costs associated to its production like
the ones coming from supplying fuel.
We simplify any extra costs by making the investment larger.
These are usually further constrained by carbon emissions but in this occasion
we set a hard upper limit that is less than the variable generator.

```python
>>> n.parameter.converter_capacityparam.loc[("R1_data", "2030", "Dispatchable"), ("unitsLowerLimit", "unitsUpperLimit")] = (0, 3)
>>> n.parameter.converter_coefficient.loc[("Dispatchable", "2030", "Powergeneration", "Electricity"), ("coefficient")] = 1
>>> n.parameter.accounting_converterunits.loc[("OMFix", "R1_data", "Dispatchable", "2030"), "perUnitBuild"] = 30
>>> n.parameter.converter_techparam.loc[("Dispatchable", "2030"), "lifeTime"] = 40

```

The load of our system should look similar like the one of the last example.
The secured capacity always refers to the peak load of our model, in this case
6 units (which can be MW for example).

```python
>>> n.profile.sourcesink_profile.loc[("R1_data", "2030", "Demand", "Electricity", "fixed"), ["t0001", "t0002", "t0003", "t0004", "t0005", "t0006"],] = [-n for n in [1, 2, 6, 2, 1, 1]]
>>> n.profile.sourcesink_profile.fillna(0, inplace=True)
>>> n.parameter.sourcesink_config.loc[("R1_data", "2030", "Demand", "Electricity"), ("usesFixedProfile")] = 1

```

To account for the secured capacity we include a new indicator lower bound and a
mapping to the indicators associated with the limit.

```python
>>> n.parameter.accounting_indicatorbounds.loc[("R1_data", "2030", "SecuredCapacity"), ("useLower", "lowerValue")] = (1, 6)
>>> n.parameter.accounting_perindicator.loc[("SecuredCapacity", "VariableCapacity", "R1_data", "2030"), "perIndicator"] = 0.2
>>> n.parameter.accounting_perindicator.loc[("SecuredCapacity", "DispatchCapacity", "R1_data", "2030"), "perIndicator"] = 1

```

We then add the contribution of each unit to the indicators.
This is a capacity factor associated to the availability of the converter.

```python
>>> n.parameter.accounting_converterunits.loc[("DispatchCapacity", "R1_data", "Dispatchable", "2030"), "perUnitBuild"] = 1
>>> n.parameter.accounting_converterunits.loc[("VariableCapacity", "R1_data", "VariableGen", "2030"), "perUnitBuild"] = 1

```

In its current state, the model is infeasible as there is not enough
dispatchable capacity available.
To have insights of the model we will need to add a slack variable which we can
do as follows.

```python
>>> n.parameter.accounting_indicatorbounds.loc[("R1_data", "2030", "SlackCapacity"), ("isVariable", "useLower", "lowerValue")] = (1, 1, 0)
>>> n.parameter.accounting_perindicator.loc[("SecuredCapacity", "SlackCapacity", "R1_data", "2030"), "perIndicator"] = 1
>>> n.parameter.accounting_perindicator.loc[("SlackCost", "SlackCapacity", "R1_data", "2030"), "perIndicator"] = 1
>>> n.parameter.accounting_perindicator.loc[("SystemCost", "SlackCost", "global", "horizon"), "perIndicator"] = 10000

```

Now the model should be feasible.

```python
>>> n.set.add(["2030"], "yearssel")
>>> n.datadir = "slack_model_2"
>>> n.write(fileformat="dat")
>>> ();n.run(timeend=6, read_result=True);()
(...)

```

The system costs are really high because of the need for slack.

```python
>>> n.result["indicator_accounting"].loc[("global", "horizon", "SystemCost"), "value"]
10140.0

```
