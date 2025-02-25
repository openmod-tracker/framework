Change to new capacity model for REMix fixing problems like random
decommissioning of units. Makes different accounting possible for different
model years (breaking). Introduces `remix run` argument "roundcoefsdigits".

## Feature changes

* introduction of a new capacity model (!434)
* extends accounting to also include accounting years (!434)
* A new `remix run` argument "roundcoefsdigits" is introduced. It facilitates
  the specification of the amount of decimal places to which profile and
  annuities are rounded REMix-internally (by default 5) if "roundcoefs" is
  activated. (!436)

## Technical changes

None.

## Breaking changes to input

* Parameter tables for accounting files all include an additional "accYears"
  index column now; previous REMix models need to be adapted. (!434)
* Accounting for slack indicators changed and therefore slack costs need to be
  updated in input data. (!434)

## Breaking changes to output

* If "roundcoefs=1" is given to `remix run`, profiles will now be rounded to
  five decimal places by default, not three like previously. This can be
  customised via the newly introduced "roundcoefsdigits" argument. (!436)

## Manually updated tests

* all accounting files updated to include year index (!434)
