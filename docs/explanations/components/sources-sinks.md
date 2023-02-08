---
title: "Sources and Sinks"
lang: en-US
---
# Sources and Sinks



## General concept
The goal of an energy system model is to meet an externally specified demand for one or more commodities based on certain criteria such as minimum cost. Such a demand is generally referred to as a sink. In order to meet this demand, commodities are produced, converted, stored and imported. The source of a commodity, in the sense of its generation, can be either inside or outside the model scope. If the generation is inside the system boundary, then the generation is explicitly modeled, e.g. electricity from a wind turbine, if it is outside, then the commodity flows are treated as imports.  

```{figure} /img/SourceSink_concept.svg
:align: center
Figure: Schema of a simple ESM.
``` 

## Mathematical formulation
Sinks and sources can either be specified by an hourly flow or limited in their annual sum:

```{math}
\text{SourceSink} = \sum_{timesteps}(\text{SourceSinkFlows}_\text{t}).
```

