Small update with a few changes and a breaking change to input.

## Feature changes

* If you use the `Instance.parameter.add()` method, the list of available names
  is now included in the error message, in case you specify a name, which is not
  available (useful if you had a typo). (!415)
* If you are using Gurobi as your solver, you can now specify the amount of
  non-zeros above which a column will be treated as dense via the new "bardense"
  argument. (!410)
* Bugfix: The '_fill_ts': boolean variable in GDXEval.get_symbol can now be passed
  down to read_gdx_symol and is not always True. This decreases the loading time
  significantly. (!420)
* The "barcolnz" parameter of the CPLEX solver is set to "bardense" if given
  (previously only worked with Gurobi solver). It is overwriting the "barcolnz"
  parameter if both are given. (!419)
* Non-balanced storage modeling is now possible. The circular constraint is
  removed for storage reservoirs that use the `reservoirparam` specification
  `nonCircular`. On top of that, it is possible to provide an initial filling
  level (level before the first time step) for a `nonCircular` storage with the
  `initialLevel` parameter. (!368)
* With `remix run capsfromgdx=<file_name>.gdx` the capacities for converter,
  storage, and transfer technologies will be overwritten based on the content of
  the given *.gdx file. This influences the parameter "unitsBuild". With
  "fixedcapsfromgdx" also "unitsUpperLimit" and "unitsLowerLimit" are set to
  that same value. (!409)
* The new `remix run` argument "solvermethod" can be used to specify if a model
  is to be solved with one of the methods "barrier", "primal" (simplex), "dual"
  (simplex), "concurrent", or "automatic". This only works if the chosen method
  is available for the chosen solver, otherwise a simplex method is defined as
  fallback option. The general default is "barrier". (!418)
* Adds example to `GDXEval.get_symbol()` method to improve usability. (!430)
* Removes input argument "scen_names" from `GDXEval.get_symbol()` method, taking
  attribute "_scen_names" of `GDXEval` object instead (which should be the same
  in any case). (!430)

## Technical changes

* `pytest-xdist` is only applied in the testing of `gitlab-ci` and not for local
  installation. (!408)
* `numpy` was constrained to `<2.0` because of incompatibility issues of a couple
  of dependencies. (!411)
* If very long file paths and the Gurobi solver with the dense columns option are
  used, REMix crashed during decode("ascii"), "utf-8" is now used instead. (!412)
* Previous template "merge_request" is now "Default" when opening up a new Merge
Request on GitLab. (!421)
* The obsolete parameter "linksDelta" is removed from the parameter list of
  "transfer_linksparam", because it is not part of the framework anymore. The
  same functionality can be achieved by using an indicator in
  "accounting_indicatorbounds_links". (!423)
* GDXEval class now automatically casts strings to a Path object in order to deal
  with both Linux and Windows paths. (!424)
* New parameters "converter_caps_novintage_ext" and "storage_caps_novintage_ext"
  are defined to allow reporting of capacity limits correctly irrespective of
  amount of vintage years. (!418)
* Refactored merge dataframes function to preserve order of columns. (!425)
* Solver options have been separated into different files to be included in
  other methods. (!427)

## Breaking changes to input

* The `Instance` class does not fill missing values with the default ones
  anymore. Missing values are treated as 0 by GAMS. To retain the old behavior
  of the `Instance` class, pass `fill_missing_with_defaults` to the `write`
  method:

  ```instance.write(fill_missing_with_defaults=True)```

  (!416)
* The `remix run` "lpmethod" to specify the solver method for arbitrary solvers
  is discontinued. It only has an effect if it is the actual name of that
  parameter for the specified solver. The new general REMix argument is called
  "solvermethod". For the solver "HiGHS" an additional solver argument
  "highssolver" is defined, because its original is already occupied
  REMix-internally. (!428)
* The `GDXEval.get_symbol()` method does not accept an input argument
  "scen_names" anymore. (!430)

## Breaking changes to output

* The option "capsfromgdx" of `remix run` does not fix upper and lower unit
  limits anymore, the new option "fixedcapsfromgdx" does. (!409)
* Previously, units and links could be decommissioned before the end of their
  lifeTime in certain cases. This is not possible anymore and alters model
  output wherever it was cheaper before to decommission technologies with must-run
  capacities in favor of expanding other technologies. (!418)
* Upper and lower limits of converter and storage capacities are now reported
  correctly, also for more than one vintage year. This was not the case
  previously. (!418)

## Manually updated tests

* `storage/circularity` (NEW) (!368 & !409)
* All instances that had decommissioning in their results until now had to be
  updated due to fixed capacity model, i.e. tests `carbonbudget`, `decom`,
  `mga` and `pareto`. (!418)
* `instances/loadgdx_capsfromgdx` (NEW) (!409)
* `instances/loadgdx_fixedcapsfromgdx` (NEW) (!409)
* `transfer/aggregation/*` (renamed "line" to "link") (!409)
* `methods/mgs` (deviations due to code changes) (!427)
* `instances/carbonbudget` (minor deviations due to solver options) (!427)
* `converter/PartialLoadDtl` (minor deviations due to solver options) (!427)
