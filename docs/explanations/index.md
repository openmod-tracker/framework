---
title: Explanations
lang: en-US
---

(explanations_label)=
# Explanations

Welcome to REMix explanations! In this space, we provide in-depth background information on specific technologies
relevant to future energy systems and how they can be modeled in REMix. If you haven't worked with REMix yet, you can
head over to {ref}`the tutorials <tutorials_introduction_label>` to get a hands-on introduction into the model.

Each explanation page provide

- a summary of the components of an energy system model and the modeling approaches implemented in REMix
- a summary of real-world aspects of a technology
- a summary of transtion and simplifications for modeling the respective technology in REMix
- a summary of respective data needs and requirements
- target group formulation on technology-page
	* background knowledge on technologies needed
	* background competency in REMix-modeling needed, if not available, please refer to tutorials.

## Target group of explanations

We wrote this part for users who

- are aware of the different model components (modules) but do not know about
  all capabilities
- are able to provide inputs be it time series or techno-economic parameters
  (but don't understand exactly what everything means and how to modify it)
- can build and modify instances and run REMix and
- have run models comprising at least the following features
  * different converter types (fossil-fired gen with CO2 accounting; renewables)
  * sink/source for demand modling
  * cost minimization
  * energy transmission (only electricity via transport model)
  * generic storage (but no differences between different storage technologies
  * electric vehicle modeling and respective adaptations to storage modeling
  * combined optimization of dispatch and expansion

If you miss some of the above mentioned features we recommend you to have a look at the
{ref}`Tutorials <tutorials_basic_label>` first.

The explanations space is structured in three sections. Modules provides an
explanatory reference of REMix modeling entities such as converters, buses,
sources and sinks. Technologies introduces specific technologies and how they
are modeled in REMix. In the section Methods, users find a deeper dive into
some additional methods such as Mixed-Integer Programming in REMix.

```{toctree}
:glob:
:maxdepth: 2

components/index
technology-concepts/index
methods/index
```