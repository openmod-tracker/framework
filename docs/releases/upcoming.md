Introduces remix run argument "roundcoefsdigits"

## Feature changes

* A new `remix run` argument "roundcoefsdigits" is introduced. It facilitates
  the specification of the amount of decimal places to which profile and
  annuities are rounded REMix-internally (by default 5) if "roundcoefs" is
  activated. (!436)

## Technical changes

None.

## Breaking changes to input

None.

## Breaking changes to output

* If "roundcoefs=1" is given to `remix run`, profiles will now be rounded to
  five decimal places by default, not three like previously. This can be
  customised via the newly introduced "roundcoefsdigits" argument. (!436)

## Manually updated tests

None.
