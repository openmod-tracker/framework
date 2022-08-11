---
title: Sets
lang: en-UK
---
 # Sets
 Sets are indices of variables.
 ## Input Files
 ### timeModel
 Time model describes the model time steps.
 ### nodesModel
 Nodes model describes the model regions.
 ### nodesData
 Nodes data describes the model data nodes.
 ### nodesModelToCalc
 Nodes model to calculate describes the model data nodes to be accounted for.
 ### aggregateNodesModel
 Aggregate nodes model describes the mapping between model nodes and data nodes.
 ### vintage
 Vintage describes the technologies vintage classes.
 ### years
 Years describes the modelling years.
 ### yearsToCalc
 Years to calculate describes the subset of years the model calculates.
 ### activity
 Activity describes the storage and converter activities.
 ### gridSegments
 Grid segments describes ..
 ### linksData
 Links data describes the transport links.
 ### distanceType
 Distance type describes the transport type, whether land or sea.
 ### commodity
 Commodity describes the energy carriers (e.g. electricity, heat, fuel).
 ### indicator
 Indicator describes techno-economic parameters for units, lines and activities, which are balanced across temporal and spatial scales.
 ### techs
 Techs describes the converter, sources and sinks, storage and transport technologies.
 ### converter_techs
 Converter techs describes the converter technologies in the model.
 ### storage_techs
 Storage techs describes the storage technologies in the model.
 ### transport_techs
 Transport techs describes the transport technologies in the model.
 ### sourcesink_techs
 Sources and sinks describes the source and sink technologies in the model.
 ### degradation_states
 Degradation states.
 ### soc_statesIn
 States of charge.
 ### transport_linkStartEnd
 Transport links describes the start and end model nodes.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| start | Link start | Region where the link connection starts | enum:[0,1] |
| end | Link end | Region where the link connection ends | enum:[0,1] |
 
 ### accNodes
 Accounting nodes describes the nodes to be accounted for in the model.
 ### map_accNodes
 Accounting nodes describes the mapping between model accounting nodes and data nodes.
