---
title: Components
lang: en-US
---

# Modeling concept of REMix

In the following sections, details on the abstract modeling concept applied in REMix are introduced. REMix builds upon
a couple of building blocks:

- commodities,
- indicators,
- converters,
- sources and sinks,
- storages as well as
- transport.

## Commodities

Commodities are energy carriers or other physical flows (e.g., fuels, electricity, heat, etc.). They need to have
dedicated sources and sinks if any exogenous demand is given. Inside the system boundary they can be stored,
transported and converted into other commodities.

## Indicators

Indicators are used for accounting purposes (e.g., costs, firm capacities, land use, CO<sub>2</sub>, etc.). They
typically account for non-physical or non-restricted flows and are calculated based on associated units, lines,
activities, etc.. Indicators can be balanced across single model nodes, globally or according to custom regions.
Similarly they can account for individual years or planning horizons.

## Converters

Converters are technologies which allow conversion processes from one commodity to another commodity. Conversion
activities have to be assigned to converters. These activities describe the ratios between input commodities and output
commodities. A converter also can have multiple different activities (e.g. generation of power and generation of heat).

## Sources and Sinks

Sources and sinks describe physical commodity flows across the system boundary. They represent, for example, fuel
imports from a global market or emissions into the environment. These flows can be connected with monetary costs in the
form of indicators. Additionally, it is possible to limit availability.

## Storages

Storages can store commodities and therefore introduce a temperoal shift between supply or generation and demand or
consumption.

## Transport lines

Transport lines allow the transport of a single commodity between different model nodes: While conversion of
commodities can only happen within the same respective node of the model (e.g. from fuel to electricity at model node
A), transport line can ship fuel from model node B to A, which could then be converted to electricity.

The following sections introduce the mentioned building blocks in detail.

```{toctree}
:glob:
:maxdepth: 1

commodity-balancing
indicators
sources-sinks
conversion
storage
transport
```