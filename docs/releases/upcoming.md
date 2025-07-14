Change to new capacity model for REMix fixing problems like random
decommissioning of units. Makes different accounting possible for different
model years (breaking). Introduces `remix run` argument "roundcoefsdigits". 
Fixes potential issues with upper and lower boundaries in myopic runs. 
Implements and fixes various solver options, fixes MOSEK default solver options and complements "ordering" option defaults.
Fixes decommissioning of units and links in pathway optimisation for when `freeDecom=1` and more than one vintage for tech.

## Feature changes

* Introduces a new capacity model. (!434)
* Extends accounting to also include accounting years. (!434)
* A new `remix run` argument "roundcoefsdigits" is introduced. It facilitates
  the specification of the amount of decimal places to which profile and
  annuities are rounded REMix-internally (by default 5) if "roundcoefs" is
  activated. (!436)
* Better numerical properties and proper detection of the objective range 
  by solvers such as Gurobi. (!437)
* Doubles potentials for wind and PV installations in tutorial 101 (which
  affects tutorials 102 and 103). (!438)
* Fixes `remix run` argument `fixedcapsfromgdx` for when units are decommissioned at the end of their lifeTime if this is before the first of yearsToCalc (=yearsSel). (!441)
* Implements solver option "scaling" for all solvers, renames "auto" to "standard" and adds "aggressive" option. (!443)
* Implements "numericfocus" as solver option for Gurobi. (!443)
* Fixes bug in implementation of solver options "solvermethod", "passproblem", and "ordering". (!443)
* Fixes bug in pathway optimisations with `pathopt=foresight` or `pathopt=myopic` for when there are technologies with the technology parameter `freeDecom=1`. (!444)

## Technical changes

* Removed defining variables in the indicator accounting model to obtain better
  numerical properties and proper detection of the objective range by solvers
  such as Gurobi. (!437)
* Changed indicator_accounting_ref as a reference symbol to inicator_accounting, 
  which contains the same calculation as the accounint equation model. (!437)
* Added indicator_accouting_var which replaces the old indicator_accounting_ref.
  This symbol now contains only the values for indicators which have been declared
  as variables. (!437)
* Updates tutorials by including new accYears index. (!438)
* Fixes a bug in the postcalc reporting which omitted still-to-pay investments
  from previous periods. (!440)
* Adapts converter_decomTech, storage_decomTech, and transfer_decomTech for cases when lifeTime is too small to reach first of yearsToCalc. (!441)
* Removes condition to filter out technologies that are not in converter_usedTechs or storage_usedTechs when deriving converter_caps_novintage_ext storage_caps_novintage_ext respectively. (!441)
* Fixes bug of set transfer_decomTech being overwritten after first instantiation. (!441)
* Fixes lower and upper unit and link bounds to avoid infeasibilities in myopic calculations where tolerance bounds are violated (e.g. if accuracy is set rather low). (!407)
* Fixes bug in default MOSEK solver options that lead to failing runs with this solver. (!442)
* Complements "ordering" option for solvers for case when "Nested Dissection" is NOT the chosen option. (!442)
* Updates documentation on "densecol" CLI argument to `remix run` (used to be "bardense" once, but changed in previous release). (!442)
* Fixes total units (and links) that derive from faulty accounting of decommissioned units (and links) for technologies with more than one vintage and `freeDecom=1` (in target optimisation runs). (!446)
* Adds future warnings that GAMS <48 and Python <3.11 will be deprecated with REMix 0.14.0. (!448)

## Breaking changes to input

* Parameter tables for accounting files all include an additional "accYears"
  index column now; previous REMix models need to be adapted. (!434)
* Accounting for slack indicators changed: only variable slack indicators are
  affected ("isVariable=1" in accounting_indicatorBounds). If the indicator that
  the slack indicator is referring to is defined with "integral=1", the
  accounting is not only done for the calculated years but also years in
  between and a certain number of years after the last calculated year (as
  defined by endyear in accounting_indicatorBounds). If this indicator is not
  defined as integral ("integral=0" in accounting_indicatorBounds), only the
  calculated years are considered. This needs to be taken into account when
  assigning costs to the slack indicators. (!434)

## Breaking changes to output

* If "roundcoefs=1" is given to `remix run`, profiles will now be rounded to
  five decimal places by default, not three like previously. This can be
  customised via the newly introduced "roundcoefsdigits" argument. (!436)
* Some output elements in the symbols accounting_indicators_ref and
  marginals_indicator_bounds are no longer available. (!437)
* Tutorials 101, 102, 103 will show different results because of doubled wind
  and PV potentials. (!438)
* Reports decommissioned units and links now also when they are decommissioned before the first of yearsToCalc. (!441)
* Results will not wrongly report decommissioned units or links when freeDecom feature got them out of the model already in earlier model years. (!407)
* Unit and link capacities might change for technologies with `freeDecom=1` for pathway optimisations. Up until the introduced fixed they were incorrectly not decommissioned at the end of their life time if they were built in a year outside of yearsToCalc. (!444)
* Decommissioned units (and links) will correctly be subtracted from total units (and links) and not still appear after the end of their life time. (!446)

## Manually updated tests

* All accounting files are updated to include year index. (!434)
* Adds indicator_accounting_ref to global testing symbols. (!437)
* Updated carbonbudget, capsfromgdx, fixedcaps from gdx, and shipping (!437)
    * Several TCs have been updated to account for the missing output elements 
      (carbonbudget, decom, etc.)
    * Datasets for MGA and Pareto have lower gas prices and removed carbon pricing
      to obtain actually differences in results in their respective TCs.
    * Some TCs have large deviations (shipping, fixedcapsfromgdx) most likely due
      to the move of the timefrac division in definition.gms
* Introduces new test cases to check that units decommissioned at end of lifeTime are reported similarly to units decommissioned before that (only possible with `freeDecom=1`). (!441)
* Updates `test/instances/decom`. (!441)
* Fixes `test_gdx_eval_init()` which got broken with !437 through adding new symbol "indicator_accounting_var". (!441)
* Corrects/Improves DecomCost/vintage in `test/decom_with_upper_limit_of_zero`. (!444)
* Introduces `test/freeDecom/foresight` and `test/freeDecom/myopic`. (!444)
* Introduces `test/freeDecom/target` and `test/freeDecom/target/2nd-vintage`. (!446)
