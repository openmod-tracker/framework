## Feature changes

None

## Technical changes

* Removed defining variables in the indicator accounting model to obtain better 
  numerical properties and proper detection of the objective range by solvers 
  such as Gurobi. (!437)

## Breaking changes to input

None

## Breaking changes to output

* Some output elements in the symbols accounting_indicators_ref and 
  marginals_indicator_bounds are no longer available. (!437)

## Manually updated tests

None
