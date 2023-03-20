---
title: Modeling concept of REMix
lang: en-US
---

(modeling_concept_label)=

# Modeling concept of REMix

Welcome to the introduction of the modeling concept of REMix!
In this space, we provide in-depth background information on specific
technologies relevant to future energy systems and how they can be modeled in
REMix.
If you have not worked with REMix yet, you can head over to
{ref}`the tutorials <tutorials_introduction_label>` to get a hands-on
introduction into the model.

Each explanation page provides

-   a summary of the components of an energy system model and the modeling
    approaches implemented in REMix
-   a summary of real-world aspects of a technology
-   a summary of transtion and simplifications for modeling the respective
    technology in REMix
-   a summary of respective data needs and requirements
-   target group formulation on technology-page
    -   background knowledge on technologies needed
    -   background competency in REMix-modeling needed, if not available, please
        refer to tutorials.

## Target group

This part of the documentation is for users who

-   are aware of the different model components (modules) but do not know about
    all capabilities
-   are able to provide inputs be it time series or techno-economic parameters
    (but don't understand exactly what everything means and how to modify it)
-   can build and modify instances and run REMix and
-   have run models comprising at least the following features
    -   different converter types (fossil-fired gen with CO<sub>2</sub>
        accounting; renewables)
    -   source/sink for demand modeling
    -   cost minimization
    -   energy transmission (only electricity via transport model)
    -   generic storage (but no differences between different storage
        technologies)
    -   electric-vehicle modeling and respective adaptations to storage modeling
    -   combined optimization of dispatch and expansion

If you miss some of the above mentioned features, we recommend you to have a
look at the {ref}`Tutorials <tutorials_basic_label>` first.

## Content summary

In the following sections, details on the abstract modeling concept applied in
REMix are introduced. An overview of these is given in
{ref}`Basic building blocks of REMix <basic_building_blocks_label>`.

```{toctree}
:glob:
:maxdepth: 1

basic_building_blocks
commodities
indicators
converters
sources-sinks
storages
transport
```
