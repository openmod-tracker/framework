Major update with new features and some breakout changes to input.

## Feature changes:

## Technical changes:

## Breaking changes to input:

* The `Instance` class does not fill missing values with the default ones
  any more. Missing values are treated as 0 by GAMS. To retain the old behavior
  of the `Instance` class, pass the `fill_missing_with_defaults` on the `write`
  method:

  ```instance.write(fill_missing_with_defaults=True)```

  (!416)

## Breaking changes to output:

## Manually updated tests:
