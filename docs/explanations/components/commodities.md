---
title: Commodities
lang: en-US
---

# Commodities

The commodities represent energy carriers or physical goods in the REMix model and therefore are the nodes in the
mathematical graph representation of a modeled system. Within a single model region multiple commodities can be
defined, for example to account for different energy carriers like heat, electrical power or natural gas.

The commodities form a central element in every model, as the balancing is based on them. All incoming and outgoing
streams (as illustrated in the figure) will sum up to zero in each timestep of a model.

```{figure} /img/REMix_commodities.svg
:align: center
Figure: Illustration of a single commodity in REMix.
```

```{math}
0 = \sum_{i\in \text{inputs}} \dot{E}_{i} + \sum_{o\in \text{outputs}} \dot{E}_{o}
```

The sign convention in REMix is defined as follows: The value of production, import or transport into a model node is
positive in the commodity balance. A commodity consumed, exported (e.g. demand) or transported out of a model node will
have a negative value. This definition also has implications for the definitions of the data related to all components
of REMix.

```{note}
- **Sources and sinks:** Positive sign is supply, negative sign demand.
- **Converters:** A positive sign represents production of a commodity, a negative sign consumption.
- **Transport:** Transport loss coefficients always have negative sign. A transport line flow is positive if it follows
  the line's definition (from start to end) and negative if it the flow is in reversed direction.
- **Storage:** Discharging has a positive sign, charging a negative sign.
```
