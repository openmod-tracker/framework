---
title: Sources and Sinks
lang: en-US
---

# Sources and Sinks

Sources and Sinks are used to model commodity flow crossing the system's boundary. For example, exogenic demand like
household heating or industrial gas demand or supply of energy like imports from non-modeled regions can be modeled
with this component.

A source or a sink is always linked to a commodity within the nodal balance as see in the figure below. It cannot be
directly associated with a converter, storage or transport line.

```{figure} /img/REMix_sources-sinks.svg
:align: center
Figure: Illustration of a Source and a Sink with a single commodity in REMix.
```

## Distinction from converters

Contrasting to converters, sources and sinks will always have one single flow associated with a single component. If a
component acts as a source or as a sink is defined by the data and through the commodity balance
{ref}`sign definition <explanations_commodities_label>`: A flow from a source into the modeled system has a positive
value, a flow leaving the modeled system has a negative value.

The value of the flow can have upper and lower limits, follow a predefined fixed timeseries or simply have a constant
value. It is also possible to limit the total production or consumption of the source or the sink by constraining the
annual flow. The capacity of the component cannot be expanded as it is the case for converters. Therefore, the most
common use case for sources and sinks in your model are usually

- demand modeling, where the demand follows a fixed timeseries or has a constant value and
- import and export modeling, where a commodity can be imported or exported into the system at a limited rate.

For example, when modeling renewable electricity production with photovoltaic plants you do not necessarily need to use
a source component. Different approaches possible (not an exhaustive list) are shown in the figure below:

- a) Direct electricity production by the source, e.g. by following a upper production limit profile. Since a single
  source is used, the production capacity is fixed exogeniously. This is therefore the most simple approach.
- b) Production of a solar radiation commodity by a source and using a converter to produce electricity with the solar
  radiation input. With this, the PV plant capacity can be calculated endogeniously.
- c) Direct production of electricity using a converter, that does not take any inputs but is restricted in its
  activity profile. This also has the capability to calculate the PV plant capacity as a result of the optimization but
  is simpler than variant b) looking at the mathematical complexity.

That means, depending on your modeling goal, you need to choose the approach.

```{figure} /img/REMix_sources-sinks-renewable-options.svg
:align: center
Figure: Illustration of a Source and a Sink with a single commodity in REMix.
```
