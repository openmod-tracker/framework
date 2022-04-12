---
title: Feature overview
lang: en-US
---

# Feature overview

[//]: # (TODO: Provide the links to the Tutorials which introduce a particular feature the first time)

# Overview about model features
REMix-MISO comes with several features to address a large variety of research questions in the field of energy systems analysis. In general we distinguish most of these features between planning of operation (dispatch optimization) and investments into new system components (expansion planning). Usually, the optimization is done as a minimization of costs. However, what to minimize is rather a matter of input data you provide to REMix-MISO.

In addition, there are technical features which may help you to performantly solve your model or to scale and modify a model according to your specific needs. In the following, we also shortly introduce those features, which are described in more detail in [Explanations](../explanations/features.md)

## Dispatch optimization
This is a basic feature of the model framework which is frequently used. It refers to the optimal operation of a model component (e.g., a power plant). In REMix-MISO this is basically related to the activity of the converter and storage units which can operate inbetween defined limits (e.g. the rated power of a power plant represents an upper activity limit). The way how the dispatch operation is done can be modified by several additional sub-features, which are introduced in the following:

### Optimal power flow
The optimal power flow refers to power transmission problems in electricity grids (>220 kV), where the dispatch of grid-connected power plants is optimized, e.g., to minimize power production costs or losses for power transmission. As REMix-MISO is a linear model, this feature is only implemented with linear power flow constraints which are usually referred to as DC-power flow constraints.

### Unit commitment
Especially the operation of large thermal power plants is subject to technical constraints such as ramping or minimum down-times (a power plant is turned off). To perform a dispatch optimization with respect to these constraints, one needs to use integer variables. The associated unit commitment problems are a very common problem class in the field of electrical power engineering and optimal scheduling of power plant portfolios of utilities. Solving such mixed-integer linear optimization problems is particularly useful when distinct power plant units should be explicitly modeled. Hence, if you have a world model where Europe is a single model region, unit commitment is just overkill.

### Rolling horizon dispatch (in development)
One strong assumption of optimization models is that they implicitly have the perspective of a central planner having perfect information and thus perfect foresight in terms of events to be expected within the optimization time horizon. For gaining insights into an ideal energy system of the future this might be okay. However, if your model shall rather serve as a real-world model simulation, you may want to avoid decisions based on perfect foresight. Therefore, you may use the rolling horizon dispatch which limits the temporal foresight horizon and optimizes several overlapping time horizons.

### Disruptive events
To plan energy systems which are also robust against disruptive events you may want to consider these events also in your model. However, due to the perfect foresight (see above), disruptions cannot be simply added by appropriately changing the input parameters of your model.

## Expansion planning

### Target Systems

### System transformation (path optimization)

## Multi-criterial assessments

# Technical features

## Adjustable model scopes and resolutions

### Space

### Time

## Methods for solving

### High performance computing

[//]: # (This is a markdown comment template)



