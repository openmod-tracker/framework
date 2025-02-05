(Breaking) Updates to the `GDXEval.get_symbol()` method, fixing tutorials and
removing inplace=True's from codebase.

## Feature changes

* None

## Technical changes

* An example is added to `GDXEval.get_symbol()` method and `GDXEval.__init__()`
  and docstrings complemented. Also, the `.get_symbol()` method now takes the
  scen_names attribute from `.init()` instead of accepting it as a keyword
  argument. (!430)
* Introduces try/except in `GDXEval.get_symbol()` to handle differing sets
  among gdx files passed using the "sel_dict" argument. (!431)
* Replaces tuple indexers with lists, for example, from
  `[("R4_data", "R2_data", "R3_data"), m.set.yearssel, ["Demand"], ["Elec"]]` to
  `[["R4_data", "R2_data", "R3_data"], m.set.yearssel, ["Demand"], ["Elec"]]`
  (!432)
* Removes/Replaces `inplace=True`'s in all files. (!432)
* Fixes assert statement in `GDXEval.get_symbol()` to only test if `_gdx`
  attribute is iterable. (!432)

## Breaking changes to input

* `GDXEval.get_symbol()` does not accept the input argument "scen_names"
  anymore, using _scen_names attribute instead that can be specified at
  initialisation with `GDXEval(..., scen_names=[...])`. (!430)

## Breaking changes to output

* None

## Manually updated tests

* None
