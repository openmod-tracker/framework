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

For example, when modeling renewable electricity production, using a converter instead of a source might be useful:
When modeling a photovoltaic plant and you want the component to be expandible, you cannot use a single source. Either
you model a source for solar radiation, a solar radiation commodity and a converter to convert the solar radiation to electricity, or you directly use a converter, that has zero inputs, but follows an upper activity profile. Since the
first approach introduces more (and unnecessary) complexity to your model and therefore using the second approach might
be favorable.
