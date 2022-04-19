[![Release](https://gitlab.dlr.de/miso/miso-plain/badges/main/release.svg)](https://gitlab.dlr.de/nits_fe/ior2a/-/commits/main)
[![License](https://img.shields.io/badge/License-BSD_3--Clause-blue.svg)](https://opensource.org/licenses/BSD-3-Clause)
[![Pipeline Status](https://gitlab.dlr.de/miso/miso-plain/badges/main/pipeline.svg)](https://gitlab.dlr.de/nits_fe/ior2a/-/commits/main)

# REMix-MISO
As of July 2020 , this repository contains the codebase for the prototype of the new REMix-OptiMo successor

For the documentation of REMix-MISO see https://miso.pages.gitlab.dlr.de/miso-plain/


## Model structure

### General idea 
- Core code contains variables, parameters, equations forming the basic building blocks 
- Case-driven content can be interfaced to this basis 
- Designed to provide flexibility in commodities and unit values

### Layout
All model elements are structured into the following categories:
1. **Commodities** : can be understood as energy carriers (e.g. electricity, heat, fuel)
 - Property: they can be converted, stored or transported 
 - They trace energy flows: the energy balance equation applies for each commodity
 - *core_sourcesink.gms* models energy flows from source to sink for each commodity and respective technologies
 - *core_balance.gms* contains the balance equations
 
2. **Indicators** : techno-economic parameters and variables associated to units, lines , activities 
(e.g. costs: associated to per unit built)
- They are balanced across temporal and spatial scales
- *core_accounting.gms* describes indicator constraints

3. **Converters** : every entity that converts energy from one form to another (e.g. PV generators, Wind Turbine, Fuel cell)
- They consist of Units and Activities
    - Units refer to no. of units as a function of nodes, technology, no. of years since installation, no. of years left before decommisioning
    - Activities describe the 'action of energy conversion' in terms of conversion factors
- *core_converter.gms* models the converters

4. **Storage** : model the reservoirs for energy/commodity storage
- Based on similar structure as Units for Converters
- *core_storage.gms* models the storage reservoirs

5. **Transport** : models transport of commodities (e.g. electricity transmission)
- Based on similar structure as Units for Converters for no. of transport lines
- *core_transport.gms* models the transport lines

Apart from the ones mentioned above:
- *sets.gms* enlists all the sets i.e. nodes, years, commodities,indicators technologies etc.
- *pips.gms* implements the annotation
- *run_miso.gms* is the file that brings all the parts together for execution
