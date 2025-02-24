Cherry-picking from branch "nagsys-custom-equ" to change to new capacity model for REMix fixing problems like random decommissioning of units and makes different accounting possible for different model years. Introduces remix run argument "roundcoefsdigits".

## Feature changes

* new capacity model
* extends accounting to also include accounting years
* A new `remix run` argument "roundcoefsdigits" is introduced. It facilitates
  the specification of the amount of decimal places to which profile and
  annuities are rounded REMix-internally (by default 5) if "roundcoefs" is
  activated. (!436)

## Technical changes

None.

## Breaking changes to input

* parameter tables for accounting files all include an additional years index column now; previous REMix models need to be adapted.
* accounting for slack indicators changed and therefore slack costs need to be updated in input data

## Breaking changes to output

* If "roundcoefs=1" is given to `remix run`, profiles will now be rounded to
  five decimal places by default, not three like previously. This can be
  customised via the newly introduced "roundcoefsdigits" argument. (!436)

## Manually updated tests

* all accounting files updated to include year index
