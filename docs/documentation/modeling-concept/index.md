---
title: Modeling Energy Systems with REMix
lang: en-US
---

(modeling_concept_label)=

# Modeling Energy Systems with REMix

The figure below illustrates the modeling concept of REMix:

```{figure} /img/JOSS_overview_remix.svg
:align: center
Figure: Illustration of the structure of a REMix model.
```

(remix_concept_label)=

## Concept

- REMix is built on modeling nodes or regions
- Transport between regions
- Conversion + Source/Sink within regions
- Indicators overarching
- Aggregation methods available

REMix builds upon a couple of building blocks:

- commodities,
- indicators,
- converters,
- sources and sinks,
- storage technologies as well as
- transport.

### Commodities

Commodities are energy carriers or other physical flows (e.g., fuels,
electricity, heat, etc.).
They need to have dedicated sources and sinks if any exogenous demand is given.
Inside the system boundary they can be stored, transported and converted into
other commodities.

### Indicators

Indicators are used for accounting purposes (e.g., costs, firm capacities,
land use, CO<sub>2</sub>, etc.).
They typically account for non-physical or non-restricted flows and are
calculated based on associated units, lines, activities, etc.
Indicators can be balanced across single model nodes, globally or according to
custom regions.
Similarly, they can account for individual years or planning horizons.

### Converters

Converters are technologies which allow conversion processes from one commodity
to another commodity.
Conversion activities have to be assigned to converters.
These activities describe the ratios between input commodities and output
commodities.
A converter also can have multiple different activities (e.g. generation of
power and generation of heat).

### Sources and sinks

Sources and sinks describe physical commodity flows across the system boundary.
They represent, for example, fuel imports from a global market or emissions into
the environment.
These flows can be connected with monetary costs in the form of indicators.
Additionally, it is possible to limit availability.

### Storage technologies

Storage technologies can store commodities and therefore introduce a temporal
shift between supply or generation and demand or consumption.

### Energy transport

Transport lines allow the transport of a single commodity between different
model nodes:
while conversion of commodities can only happen within the same respective node
of the model (e.g. from fuel to electricity at model node A), transport line can
ship fuel from model node B to A, which could then be converted to electricity.

The following sections introduce the above-mentioned building blocks in detail.

(remix_domains)=

## Model data

- Data are subdivided by domains
- Some data are dependent to specific domains
- Other (related) data might depend on more/less domains

In REMix an energy system model is described by its data. All data are based on
different domains, for example the information on the total available capacity
for a power plant is differentiated by

- the region it is allocated to,
- the year the plant has been built and
- the technology class it belongs to.

Furthermore, within some domains further differentiation is possible. For
example, the efficiency of a power plant is differentiated by the technology
class it belongs to and the year the plant is built. This is however applied to
all regions of the model.

```{toctree}
:glob:
:maxdepth: 1
:hidden:

commodities
indicators
converters
sources-sinks
storages
transport
```
