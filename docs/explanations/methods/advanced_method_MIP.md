---
title: "Mixed-Integer Programming (MIP)"
lang: en-US
---
(explanations_mip_label)=

# Mixed-Integer Programming (MIP)

## MIP in general

Energy system optimization models often use a linear programming (LP) approach in order to optimize the expansion and operation of the system components. For energy systems with a low spatial resolution it presents a valid simplification since through the spatial aggregation of transmission lines and power plants a continuous expansion and dispatch can be approached.
However, as the spatial resolution of a model increases a discrete expansion and operation of transmission lines and (especially conventional) power plants becomes more realistic.

## MIP implementation in REMix

The MIP features can be switched on and off for each technology and are activated for each selected model node.

### Discrete investment decisions

The discrete expansion feature can be used for converter and transport technologies. The expansion of a power plant type or transport technology can only be realized unit-wise in each region (or between regions in the case of transport technologies) if this feature is activated.

The feature can be activated for a converter technology by setting mipUnits to 1 in converter_techParam.dat and for a transport technology by setting mipLines to 1 in transport_techParam.dat.

| :exclamation:  Currently the size of a unit is always 1 GW. |
|------------------------------------------------------------|

```{figure} /img/REMix_MIP_invest.svg
:align: center
Figure: Investment blocks using Mixed-Integer-Programming.
```

The total installed capacities P<sub>total</sub> of a power plant type in a region consists of a discrete number of units, each with a capacity of P<sub>Unit</sub>.

### Discrete dispatch decisions (Unit Commitment)

**The unit-wise dispatch can only be used for converter technologies.** When setting `mipDispatch` to `1` in
`converter_techParam.dat` the number of online units has to be an integer number. The number of online units can be
equal to or smaller than the total number of units. Therefore, power plant units can be switched on and off.

```{note}
If an upper or lower profile is set for a technology in a region in `converter_activityProfile` as well, the minimum of
the maximum load and the upper profile and the maximum of the minimum load and lower profile will be used by REMix. The
`activityLowerLimit` and `activityUpperLimit` can also be defined in `converter_techParam`. However, these values will
be overwritten by the fixed, lower and upper profiles from `converter_activityProfile`, if they are indicated there.

@alex: I do not really know, where this fits best... Do you have an idea? I feel there should be some general overview
pages on such "concepts" and information.
```

#### Part load modeling

With the `mipDispatch` approach it is possible to model minimum and maximum relative loads for converters. In general,
different activities can be defined for converters, each with an individual efficiency, minimum and maximum load. The
`coefficient`, `minLoad`, `maxLoad` and `constant` for each technology and activity can be set in
`converter_coefficent`. Below, we show three different approaches using these information to model part load operation:

1. Use `minLoad` to model part load with a constant efficiency.
2. Use `minLoad` with multiple activities to model part load with piecewise-constant efficiency.
3. Use `constant` which applies an offset to production or consumption and results in nonlinear efficiency.

The figure below illustrates the behavior of the converter with these part load modeling approaches applied. In the
example a converter is modeled, which produces electricity using natural gas. The minimum and maximum load of the
converter is 30 units and 100 units respectively for the electricity production. The required natural gas is a result
of the part load efficiency.

```{figure} /img/REMix_MIP_partload_efficiencies.svg
:align: center
Figure: Efficiency model for partload operation with Mixed-Integer-Programming.
```

```{note}
The load level of a unit is a variable called `converter_activity`. The set element that represents the activity modes
of each power plant is called `activity` as well.
```

##### Constant efficiency with minimum load

The very left subplots have a minimum and maximum operation range with a defined minimum load. The efficiency is
defined using the `coefficient` parameter. The efficiency is constant through the full operation range.

```{math}
\eta = \frac{\text{coefficient}_\text{input}}{|\text{coefficient}_\text{output}|}
```

The setup of `converter_coefficient` then looks as follows:

```
                                             coefficient  constant  minLoad
CCGT . 2030 . PowerGeneration . CH4               -150.0       0.0      0.0
CCGT . 2030 . PowerGeneration . Electricity        100.0       0.0      0.3
```

##### Piecewise-constant efficiency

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

##### Offset-converter with nonlinear efficiency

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

```{note}
Due to the different efficiencies given a constant operational range with respect to the production, the consumption
value range changes in the different setups. The first three setups do have identical full load efficiency (lower
image), thus their respective full load operation points are identical. Due to the non-constant efficiency introduced
from the piecewise and the offset converter the consumption at minimum load is higher in the second and third setup
than in the first. For the first and the last setup the minimum load efficiency is identical. The full load operation
in third setup requires higher energy input due to the lower efficiency at full load and therefore higher consumption
is observed at full load.
```

#### Minimum uptime and downtime

By setting a minimum uptime or a minimum downtime a unit that is switched on or off has to stay in this state for a minimum time. The minimum uptime and downtime in hours can be set in converter_techParam.dat as minUptime and minDowntime for each technology.

```{figure} /img/REMix_MIP_mintime.svg
:align: center
Figure: Minimum up- and downtimes using Mixed-Integer-Programming.
```

In this example the minimum uptime and downtime are set to 3 hours/time steps.

## Solver settings for MIP

Usually, the calculation time is lower when the crossover is activated (--crossover=1).
