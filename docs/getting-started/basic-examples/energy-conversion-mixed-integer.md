---
title: "Mixed-Integer Energy Conversion Units"
lang: en-US
---
(examples-mixed-integer-converter)=

# Mixed-Integer Energy Conversion Units

With mixed-integer programming (MIP) it is possible to allow for discrete decisions, such as on/off on the operational state of a plant, or investment into an integer number of units.
On this page some of the MIP features of REMix in terms of converters is shown.

## Discrete Investment Decisions

The discrete expansion feature can be used for converter and transport technologies, in this example we will show how to use it for energy conversion units.
The expansion of a technology can only be realized unit-wise in each region if this feature is activated.
The total installed capacity in a region will therefore consist of a discrete number of units, each with a predefined capacity.

```{figure} /img/REMix_MIP_invest.svg
:align: center
Figure: Investment blocks using Mixed-Integer-Programming.
```

### Example: Closed Cycle Gas Turbines

## Partload Modeling

**The unit-wise dispatch can only be used for converter technologies.** When setting `mipDispatch` to `1` in
`converter_techParam.dat` the number of online units has to be an integer number. The number of online units can be
equal to or smaller than the total number of units. Therefore, power plant units can be switched on and off.

```{note}
If an upper or lower profile is set for a technology in a region in `converter_activityProfile` as well, the minimum of
the maximum load and the upper profile and the maximum of the minimum load and lower profile will be used by REMix. The
`activityLowerLimit` and `activityUpperLimit` can also be defined in `converter_techParam`. However, these values will
be overwritten by the fixed, lower and upper profiles from `converter_activityProfile`, if they are indicated there.
```

### General Setup

With the `mipDispatch` approach it is possible to model minimum and maximum relative loads for converters. In general,
different activities can be defined for converters, each with an individual efficiency, minimum and maximum load. The
`coefficient`, `minLoad`, `maxLoad` and `constant` for each technology and activity can be set in
`converter_coefficent`. Below, we show three different approaches using these information to model part load operation:

1. Use `minLoad` to model part load with a constant efficiency.
2. Use `minLoad` with multiple activities to model part load with piecewise-constant efficiency.
3. Use `constant` which applies an offset to production or consumption and results in nonlinear efficiency.

Additionally, we are going to compare the outcome of the MIP models with a full linear model.

First, we are creating an instance according to the flowsheet shown above.

```python
>>> import numpy as np
>>> import pandas as pd
>>> from matplotlib import pyplot as plt
>>> from remix.framework.api.instance import Instance


>>> idx = pd.IndexSlice

>>> m = Instance()
>>> m.map.aggregatenodesmodel.loc[("R1_data", "R1_model"), ""] = ""
>>> m.set.yearssel = ["2030"]

```

We are setting up our objective to minimize `FuelCost` only.
A demand time series is provided ranging from 0 to 100 MW with a fixed profile.
Additionally, a source for slack electricity is introduced, which will be used in case the plant cannot be operated due to minimum output power restrictions.
The slack source needs to have a lower profile (defaults to 0) to prevent exporting electricity to slack.
Finally, marginal cost for slack (very high) and import of CH4 are assigned and a single unit of the combined cycle power plant is set up in order to see how the partload can be modeled.

```python
>>> m.parameter.accounting_perindicator.loc[("SystemCost", "FuelCost", "global", "2030"), "perIndicator"] = 1
>>> m.parameter.accounting_indicatorbounds.loc[("global", "horizon", "SystemCost"), "obj"] = -1

>>> m.profile.sourcesink_profile.loc[("R1_data", "2030", "Demand", "Electricity", "fixed"), "t0001":"t0100"] = -np.arange(1, 101)

>>> m.parameter.sourcesink_config.loc[("R1_data", "2030", "Demand", "Electricity"), "usesFixedProfile"] = 1

>>> m.parameter.sourcesink_annualsum.loc[("R1_data", "2030", "FuelImport", "CH4"), "upper"] = np.inf
>>> m.parameter.sourcesink_annualsum.loc[("R1_data", "2030", "Slack", "Electricity"), "upper"] = np.inf
>>> m.parameter.sourcesink_config.loc[("R1_data", "2030", "FuelImport", "CH4"), "usesUpperSum"] = 1
>>> m.parameter.sourcesink_config.loc[("R1_data", "2030", "Slack", "Electricity"), "usesUpperSum"] = 1

>>> m.parameter.sourcesink_config.loc[("R1_data", "2030", "Slack", "Electricity"), "usesLowerProfile"] = 1

>>> m.parameter.accounting_sourcesinkflow.loc[("FuelCost", "global", "2030", "FuelImport", "CH4"), "perFlow"] = 1
>>> m.parameter.accounting_sourcesinkflow.loc[("FuelCost", "global", "2030", "Slack", "Electricity"), "perFlow"] = 1000

>>> m.parameter.converter_capacityparam.loc[("R1_data", "2030", "CCGT"), "unitsBuild"] = 1
>>> m.parameter.converter_capacityparam.loc[("R1_data", "2030", "CCGT"), "noExpansion"] = True

>>> m.parameter.converter_techparam.loc[("CCGT", "2030"), "lifeTime"] = 1
>>> m.parameter.converter_techparam.loc[("CCGT", "2030"), "mipDispatch"] = True

```

Furthermore, we define values for the efficiency of the power plant as well as the nominal production, and minimal production.

```python
>>> nominal_production = 100
>>> minimum_production = 30
>>> maximum_efficiency = 2 / 3
>>> minimum_efficiency = 1 / 2
>>>

```

After this first setup, we will first create the full linear model and then proceed on modeling operation considering minimum part load and

- constant effciency,
- stepwise constant efficiency as well as
- two approaches for variable efficiency.

### Linear model

For the linear model we simply specify the coefficients for the `PowerGeneration` activity and the respective commodities.

```python
>>> m.parameter.converter_coefficient.loc[("CCGT", "2030", "PowerGeneration", "CH4"), "coefficient"] = -(nominal_production / maximum_efficiency)
>>> m.parameter.converter_coefficient.loc[("CCGT", "2030", "PowerGeneration", "Electricity"), "coefficient"] = nominal_production

```

### Constant efficiency with minimum load

The very left subplots have a minimum and maximum operation range with a defined minimum load. The efficiency is
defined using the `coefficient` parameter. The efficiency is constant through the full operation range.

```{math}
\eta = \frac{\text{coefficient}_\text{input}}{|\text{coefficient}_\text{output}|}
```

The setup then looks as follows:



### Piecewise-constant efficiency

Furthermore, it is possible to subdivide a converter into smaller units, each corresponding to a part-load range using
the above approach. For example, we distribute the loads on three different activities:

1. `PowerGeneration0` with an efficiency of 50 % ranging from 30 % to 53.3 % load (relative to electricity production)
2. `PowerGeneration1` with an efficiency of 58.3 % ranging from 53.3 % to 76.7 % load
3. `PowerGeneration2` with an efficiency of 66.7 % ranging from 76.7 % to 100 % load

Each of the three units has a constant efficiency as defined in the previous section. Due to the differences in
efficiency you have to either accept an overlap in the consumption curve or jumps in the production curve (not shown).
A continouus function cannot be modeled with this concept.

```
                                              coefficient  constant   minLoad
CCGT . 2030 . PowerGeneration0 . CH4          -106.666667       0.0  0.000000
CCGT . 2030 . PowerGeneration0 . Electricity    53.333333       0.0  0.562500
CCGT . 2030 . PowerGeneration1 . CH4          -131.428571       0.0  0.000000
CCGT . 2030 . PowerGeneration1 . Electricity    76.666667       0.0  0.695652
CCGT . 2030 . PowerGeneration2 . CH4          -150.000000       0.0  0.000000
CCGT . 2030 . PowerGeneration2 . Electricity   100.000000       0.0  0.766667
```

```{attention}
Remember to also set the OMVar for each activity in `accounting_converterActivity.dat` if it should be higher than 0.
```

In the default partial load setup the number of activities that are used by all units of a power plant type in a region
has to be equal to the number of online units. If the detailed partial load setup is activated (set
`mipDetailedPartialLoad` to 1 in `converter_techParam.dat`) the number of activities can exceed the number of online
units. This is useful for modeling processes with more than one product such as combined heat and power, since a unit
can operate in several activities here. However, beware that this might not make sense for single product processes, as
the unit may operate in part load and full load at the same time. Also, this setup increases the calculation time
significantly.

### Offset-converter with nonlinear efficiency

The last two variants use single acitivies again but instead the `constant` parameter is introduced to model an offset.
The two subplots to the right show the result in the third approach: Here the minimum load point is defined with the
`constant` parameter, which applies the desired efficiency at the minimum load point. The `coefficient` parameter then
determines the slope of the line in the upper plot to match the maximum load restriction. The loadoffset is the change
of load relative to the constant load point.

```{math}
\eta = \frac{\text{constant}_\text{input} + \text{coefficient}_\text{input} \cdot \text{loadoffset}}
{|\text{constant}_\text{output} + \text{coefficient}_\text{output} \cdot \text{loadoffset}|}
```

In the setup above the lowest efficiency for the non-linear efficiency should be `50 %` and the highest efficiency is
`66.7 %`. To model this, you define the minimum part load efficiency first with the constant parameter. The you
calculate the value for the coefficient in a way the sum of the electricity production is equal to the desired total
electricity production at full load and the consumption of CH4 for that point to match the desired full load efficiency
as shown in the equation above. For the middle setup (full load efficiency = `66.7 %` and part load efficiency =
`50 %`):

```
                                             coefficient  constant  minLoad
CCGT . 2030 . PowerGeneration . CH4                -90.0     -60.0      0.0
CCGT . 2030 . PowerGeneration . Electricity         70.0      30.0      0.0
```

For the right setup (full load efficiency = `50 %` and part load efficiency = `66.7 %`):

```
                                             coefficient  constant  minLoad
CCGT . 2030 . PowerGeneration . CH4               -155.0     -45.0      0.0
CCGT . 2030 . PowerGeneration . Electricity         70.0      30.0      0.0
```

The figure below illustrates the behavior of the converter with these part load modeling approaches applied. In the
example a converter is modeled, which produces electricity using natural gas. The minimum and maximum load of the
converter is 30 units and 100 units respectively for the electricity production. The required natural gas is a result
of the part load efficiency.

```{figure} /img/REMix_MIP_partload_efficiencies.svg
:align: center
Figure: Efficiency model for partload operation with Mixed-Integer-Programming.
```

```{note}
Due to the different efficiencies given a constant operational range with respect to the production, the consumption
value range changes in the different setups. The first three setups do have identical full load efficiency (lower
image), thus their respective full load operation points are identical. Due to the non-constant efficiency introduced
from the piecewise and the offset converter the consumption at minimum load is higher in the second and third setup
than in the first. For the first and the last setup the minimum load efficiency is identical. The full load operation
in third setup requires higher energy input due to the lower efficiency at full load and therefore higher consumption
is observed at full load.
```

## Discrete Units and Partload Modeling

- Combine both approaches from above and show downsides

## Minimum and Uptime and Downtime

- Make a small example for this

By setting a minimum uptime or a minimum downtime a unit that is switched on or off has to stay in this state for a minimum time. The minimum uptime and downtime in hours can be set in converter_techParam.dat as minUptime and minDowntime for each technology.

```{figure} /img/REMix_MIP_mintime.svg
:align: center
Figure: Minimum up- and downtimes using Mixed-Integer-Programming.
```

In this example the minimum uptime and downtime are set to 3 hours/time steps.

## Key Take Aways
