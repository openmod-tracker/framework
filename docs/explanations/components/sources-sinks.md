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

While it is possible and might even be convienient to model behaviour of a source or a sink with converters (
{ref}`converters can have zero inputs or zero outputs <explanations_converters_label>`), it is not considered good
practice to do so. The converter has the task to convert one commodity into a different one, which would be violated in
that case.

In contrast, sources and sinks will always have one single flow attached to them. Its value can have upper and lower
limits, follow a predefined fixed timeseries or simply have a constant value. If a component acts as a source or as a
sink is defined by {ref}`the sign convention <explanations_commodities_label>`. Therefore a flow from a source into the
modeled system has a positive value, a flow leaving the modeled system has a negative value.
