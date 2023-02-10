---
title: Indicator Accounting
lang: en-US
---

# Indicator Accounting

- What are indicators?

The accounting module has a system of abstraction called indicators. Indicators
are the accounting variables in REMix. They are used to associating relative
value to the decision variables in a model.The most fundamental application of
the accounting module is the calculation of the system cost. A model needs at
least one indicator to be optimized, namely the target variable of the {ref}`objective
function <Eq_accounting_objective>`. This has to be a quantity to be minimized or maximized during a model
optimization. Usually, we associated this indicator to the cost of the system.

Indicators can be associated to each other in accounting networks defined in the
"perIndicator" parameter table. This allows them to influence the decision
variables. The indicators are associated to each one of the core modules by
their respective accounting parameter tables. Each core module has their own
unique form of indicator assignment

- Objective function
- Relations between different variables
- ...
