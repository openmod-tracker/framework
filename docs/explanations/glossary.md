---
title: Glossary
lang: en-UK
---

# Glossary

On this page, common indicator names that are used in the REMix-MISO modelling framework are listed along with an explanation. If you feel like this list is missing an entry or you find mistakes, please feel free to apply necessary changes! The table is alphabetically sorted.

| indicator name  | explanation  | typical unit (big)  | typical unit (small)  | typical value  |
|-----------------|--------------|---------------------|-----------------------|----------------|
| _CarbonCost_      | Cost for carbon emissions set in the model. It is also possible to set a CO2 limit instead or additionally to a cost factor for carbon. | €/kt_CO2  | €/t_CO2  | ***  |
| _SlackCost_       | If there is not enough capacity to satisfy the system's demand, GAMS would just return an infeasibility statement. The slack variable allows the system to import electricity from nowhere at a _SlackCost_, so that the system can still be solved in such cases, just at a higher cost. Ideally, slack variables are not needed, but useful when setting up a model or for high-ambition scenarios.  | Mio. €/MWh  | k€/kWh  | ***  |
| _usesLowerProfile_  |  because exports are considered as negative, _usesLowerProfile=1_ disallows the corresponding commodity to be exported (do not set to 0, because tha is the default value of GAMS and thus not discernable)   | ***  | ***  | binary  |
| _usesUpperSum_  |  to tell the model the constraints of sources and sinks; if corresponding value features an upper constraint, set to _1_  | ***  | ***  | binary  |
|   |   |   |   |   |
|   |   |   |   |   |
|   |   |   |   |   |
