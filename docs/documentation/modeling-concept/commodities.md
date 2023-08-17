---
title: Commodities
lang: en-US
---

(explanations_commodities_label)=

# Commodities

## General concept
The commodities represent energy carriers or physical goods in the REMix model and therefore are the nodes in the
mathematical graph representation of a modeled system. Within a single model region multiple commodities can be
defined, for example to account for different energy carriers like heat, electrical power or natural gas.

The commodities form a central element in every model, as the balancing is based on them. All incoming and outgoing
streams (as illustrated in the figure) will sum up to zero for each commodity in each node and in each timestep of the
model. Commodties can be imported, produced, stored, transported or consumed.

```{figure} /img/REMix_commodities.svg
:align: center
Figure: Illustration of a single commodity in REMix.
```

```{math}
0 = \sum_{i\in \text{inputs}} \dot{E}_{i} + \sum_{o\in \text{outputs}} \dot{E}_{o}
```

## Sign Convention

The sign convention in REMix can be deducted from the previous equation. It is defined as follows: The value of
production, import or transport into the commodity balance at a model node is positive. A commodity consumed, exported
(e.g. demand) or transported out of a model node will have a negative value. This definition also has implications for
the definitions of the data related to all components of REMix:

- **Sources and sinks:** Positive sign is supply, negative sign demand.
- **Converters:** A positive sign in the coefficient value represents production of a commodity, a negative sign
  consumption.
- **Transport:** Transport loss coefficients always have negative sign. With a positive value, energy would be
  produced instead of lost by transport lines. Regarding the transport line flow, it is positive for a flow along the
  line's definition (from start  to end) and negative if it the flow is in reversed direction.
- **Storage:** Discharging has a positive sign for the commodity balance, charging a negative sign. The storage's
  respective balance has reversed signs, similar to the transport line flows.