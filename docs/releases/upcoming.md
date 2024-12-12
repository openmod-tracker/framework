Minor update

## Feature changes

* None

## Technical changes

* An example is added to `GDXEval.get_symbol()` method and `GDXEval.__init__()`
  and docstrings complemented. Also, the `.get_symbol()` method now takes the
  scen_names attribute from `.init()` instead of accepting it as a keyword
  argument. (!430)

## Breaking changes to input

* `GDXEval.get_symbol()` does not accept the input argument "scen_names"
  anymore. (!430)

## Breaking changes to output

* None

## Manually updated tests

* None
