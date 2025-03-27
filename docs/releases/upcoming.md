Change to new capacity model for REMix fixing problems like random
decommissioning of units. Makes different accounting possible for different
model years (breaking). Introduces `remix run` argument "roundcoefsdigits".

## Feature changes

* Introduction of a new capacity model (!434)
* Extends accounting to also include accounting years (!434)
* A new `remix run` argument "roundcoefsdigits" is introduced. It facilitates
  the specification of the amount of decimal places to which profile and
  annuities are rounded REMix-internally (by default 5) if "roundcoefs" is
  activated. (!436)
* doubles potentials for wind and PV installations in tutorial 101 (which
  affects tutorials 102 and 103) (!438)

## Technical changes

* Removed defining variables in the indicator accounting model to obtain better
  numerical properties and proper detection of the objective range by solvers
  such as Gurobi. (!437)
* update tutorials by including new accYears index (!438)
* Fixed a bug in the postcalc reporting which omitted still-to-pay investments
  from previous periods (!440)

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
* Tutorials will solve again after changes introduced in !434 (!438)
* Tutorials 101, 102, 103 will show different results because of doubled wind
  and PV potentials. (!438)

## Manually updated tests

* All accounting files updated to include year index (!434)
* Updated mga and pareto datasets to have more meaningfull testcases in terms
  of different results for different solutions. (!437)
* Updated carbonbudget, capsfromgdx, fixedcaps from gdx, and shipping (!437)
