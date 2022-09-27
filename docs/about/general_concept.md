---
title: General concept of REMix
lang: en-US
---

# General concept of REMix

The general concept of REMix builds upon four building blocks, i.e., commodities, indicators, converters, and sources and sinks.

**Commodities** are energy carriers or other physical flows (e.g., fuels, electricity, heat, etc.).
They need to have dedicated sources and sinks if any exogenous demand is given.
Inside the system boundary they can be stored, transported and converted into other commodities.

**Indicators** are used for accounting purposes (e.g., costs, firm capacities, land use, CO<sub>2</sub>, etc.).
They typically account for non-physical or non-restricted flows and are calculated based on
associated units / lines / activities / sources. Indicators can be balanced across single model nodes, globally
or according to custom regions. Similarly they can account for individual years or planning horizons.

**Converters** are technologies which allow conversion processes from one commodity to another commodity.
Conversion activities have to be assigned to converters. These activities describe the ratios between input commodities
and output commodities. A converter also can have multiple different activities (e.g. generation of power and generation of heat).
Typically the sum of all activities has to be in a range between 0 and 1.

**Sources and sinks** describe physical commodity flows across the system boundary. They represent for example fuel imports
from a global market or emissions into the environment. These flows can be connected with monetary costs in the form of indicators.
Additionally, it is possible to limit hourly or annual availability of fuels / emissions.

```{figure} /img/overview_remix_concept.svg
:align: center
Figure: Overview of converters, sources and sinks.
```
