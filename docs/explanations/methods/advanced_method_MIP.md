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

```{figure} /img/REMix_figures_MIP_invest.svg
:align: center
Figure: Investment blocks using Mixed-Integer-Programming.
```

The total installed capacities P<sub>total</sub> of a power plant type in a region consists of a discrete number of units, each with a capacity of P<sub>Unit</sub>.

### Discrete dispatch decisions (Unit Commitment)

The unit-wise dispatch can only be used for converter technologies.

When setting the mipDispatch to 1 in converter_techParam.dat the number of online units has to be an integer number. The number of online units can be equal to or smaller then the total number of units. Therefore, power plant units can be switched on and off.

#### Partial load

| :exclamation:  The load level of a power plant is a variable called "converter_activity". The set element that represents the activity modes of each power plant is called "activity" as well. |
|------------------------------------------------------------|

Different activities can be defined, each with an individual efficiency, minimum and maximum load. The activity names have to be defined in set_activities.dat in the top-most scenario since they will not be overwritten by inheritance. The coefficient (&rarr; efficiency), minLoad and maxLoad for each technology and activity can be set in converter_activityParam.dat. If an upper or lower profile is set for a technology in a region in converter_activityProfile.dat as well, the minimum of the maximum load and the upper profile and the maximum of the minimum load and lower profile will be used by REMix.
The activityLowerLimit and activityUpperLimit can also be defined in convert_techParam.dat. However, these values will be overwritten by the fixed, lower and upper profiles from converter_activityProfile.dat if they are indicated there.

Remember to also set the OMVar for each activity in accounting_converterActivity.dat if it should be higher than 0.

```{figure} /img/REMix_figures_MIP_partload.svg
:align: center
Figure: Partload operation using Mixed-Integer-Programming.
```

In this example, three activities are defined (minAct, midAct and fullAct). Each activity has a specific efficiency and minimum load. If the load of the unit is at 70% the minAct or the midAct activity can be chosen.

In the default partial load setup the number of activities that are used by all units of a power plant type in a region has to be equal to the number of online units.

If the detailed partial load setup is activated (set mipDetailedPartialLoad to 1 in converter_techParam.dat) the number of activities can exceed the number of online units since a unit can operate in several activities. However, this setup increases the calculation time significantly.

#### Minimum uptime and downtime

By setting a minimum uptime or a minimum downtime a unit that is switched on or off has to stay in this state for a minimum time. The minimum uptime and downtime in hours can be set in converter_techParam.dat as minUptime and minDowntime for each technology.

```{figure} /img/REMix_figures_MIP_mintime.svg
:align: center
Figure: Minimum up- and downtimes using Mixed-Integer-Programming.
```

In this example the minimum uptime and downtime are set to 3 hours/time steps.

## Solver settings for MIP

Usually, the calculation time is lower when the crossover is activated (--crossover=1).
