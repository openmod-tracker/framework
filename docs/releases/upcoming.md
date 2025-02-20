Removes remix run argument "roundcoefs", introduces "roundcoefsdigits" instead

## Feature changes

None.

## Technical changes

None.

## Breaking changes to input

* The `remix run` argument "roundcoefs" ceases to exist. Instead, the new
  "roundcoefsdigits" is introduced, which makes it possible to adjust to how
  many decimal digits the profiles are rounded REMix/GAMS-internally. The
  default remains, which is no rounding.

## Breaking changes to output

None.

## Manually updated tests

None.
