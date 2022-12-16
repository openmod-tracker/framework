---
title: "Mixed-Integer Programming (MIP)"
lang: en-US
---
(explanations_mip_label)=

# Mixed-Integer Programming (MIP)

## MIP in general

Energy system optimization models often use a linear programming (LP) approach in order to optimize the expansion and operation of the system components. For energy systems with a low spatial resolution it presents a valid simplification since through the spatial aggration of transmission lines and power plants a continous expansion and dispatch can be approached.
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

The unit-wise dispatch can only be used for converter technologies.

When setting `mipDispatch` to `1` in `converter_techParam.dat` the number of online units has to be an integer number.
The number of online units can be equal to or smaller then the total number of units. Therefore, power plant units can
be switched on and off.

#### Partial load

##### Modeling part load efficiency

With the `mipDispatch` approach it is possible to model minimum and maximum relative loads for converters. In general,
there are two different approaches to model such behavior:

1. Use `minLoad` and `maxload` to model part load with a constant efficiency.
2. Use `constant` which applies an offset to production or consumption and results in nonlinear efficiency.

The figure below illustrates the behavior of the converter with these part load modeling approaches applied. A
converter is modeled, which produces electricity using natural gas. The minimum and maximum load of the converter is
30 units and 100 units respectively for the electricity production. The required natural gas is a result of the part
load efficiency.

```{figure} /img/REMix_MIP_partload_efficiencies.svg
:align: center
Figure: Efficiency model for partload operation with Mixed-Integer-Programming.
```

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

The subplots in the middle and to the right show the second approach: Here the minimum load point is defined with the
`constant` parameter, which applies the desired efficiency at the minimum load point. The `coefficient` parameter
then determines the slope of the line in the upper plot to match the maximum load restriction. The loadoffset is the
change of load relative to the constant load point.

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
value range changes in the three different setups. The first and the second setup do have identical full load
efficiency (lower image), thus their respective full load operation points are identical. Due to the non-linear
efficiency introduced from the offset the consumption at minimum load is higher in the second setup than in the first.

For the first and the last setup the minimum load efficiency is identical. The full load operation in third setup
requires higher energy input due to the lower efficiency at full load.
```

##### Modeling part load with sections

Furthermore, it is possible to subdivide a converter into smaller units, each corresponding to a part-load range:

| :exclamation:  The load level of a power plant is a variable called "converter_activity". The set element that represents the activity modes of each power plant is called "activity" as well. |
|------------------------------------------------------------|

Different activities can be defined, each with an individual efficiency, minimum and maximum load. The activity names have to be defined in set_activities.dat in the top-most scenario since they will not be overwritten by inheritance. The coefficient (&rarr; efficiency), minLoad and maxLoad for each technology and activity can be set in converter_activityParam.dat. If an upper or lower profile is set for a technology in a region in converter_activityProfile.dat as well, the minimum of the maximum load and the upper profile and the maximum of the minimum load and lower profile will be used by REMix.
The activityLowerLimit and activityUpperLimit can also be defined in convert_techParam.dat. However, these values will be overwritten by the fixed, lower and upper profiles from converter_activityProfile.dat if they are indicated there.

Remember to also set the OMVar for each activity in accounting_converterActivity.dat if it should be higher than 0.

```{figure} /img/REMix_MIP_partload.svg
:align: center
Figure: Partload operation using Mixed-Integer-Programming.
```

In this example, three activities are defined (minAct, midAct and fullAct). Each activity has a specific efficiency and minimum load. If the load of the unit is at 70% the minAct or the midAct activity can be chosen.

In the default partial load setup the number of activities that are used by all units of a power plant type in a region has to be equal to the number of online units.

If the detailed partial load setup is activated (set mipDetailedPartialLoad to 1 in converter_techParam.dat) the number of activities can exceed the number of online units since a unit can operate in several activities. However, this setup increases the calculation time significantly.

#### Minimum uptime and downtime

By setting a minimum uptime or a minimum downtime a unit that is switched on or off has to stay in this state for a minimum time. The minimum uptime and downtime in hours can be set in converter_techParam.dat as minUptime and minDowntime for each technology.

```{figure} /img/REMix_MIP_mintime.svg
:align: center
Figure: Minimum up- and downtimes using Mixed-Integer-Programming.
```

In this example the minimum uptime and downtime are set to 3 hours/time steps.

## Solver settings for MIP

Usually, the calculation time is lower when the crossover is activated (--crossover=1).
