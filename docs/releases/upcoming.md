Removes remix run argument "roundcoefs", introduces "roundcoefsdigits" instead

## Feature changes

* "roundcoefsdigits" can now be given as argument to `remix run` to decide to
  how many digits profiles should be rounded REMix/GAMS-internally. (!436)

## Technical changes

* Annuity factors are now also rounded to the indicated number of digits in
  "roundcoefsdigits", not to five decimal places anymore. (!436)

## Breaking changes to input

* The `remix run` argument "roundcoefs" ceases to exist, which rounded profiles
  to three decimal places if activated. Instead, the new "roundcoefsdigits" is
  introduced, which makes it possible to adjust to how many decimal digits the
  profiles are rounded REMix/GAMS-internally. The default remains, which is no
  rounding. (!436)

## Breaking changes to output

None.

## Manually updated tests

None.
