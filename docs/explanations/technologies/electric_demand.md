---
title: "Electricity demand"
lang: en-US
---

# Electricity demand

## In general

## Modeling in REMix

## Data

### Source/Sink

**set_commodities.dat**
Example: Electricity

**set_sourcesink_techs.dat**
Example: Demand

**sourcesink_config.dat**

| sourcesink_config_parameter | Example |
| ------ | ------ |
| usesFixedProfile | Set to one to include a fixed profile for the electricity demand. The profile can be specified in sourcesink_timeSeries.dat. |

**sourcesink_timeSeries.dat**

| sourcesink_timeSeries_parameter | Example |
| ------ | ------ |
| fixed | Set the fixed profile for the electricity demand here. |