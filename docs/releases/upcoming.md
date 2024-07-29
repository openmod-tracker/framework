Small update with a few changes and a breaking change to input.

## Feature changes:

* The 'fill_ts': boolean variable in the in the GDXEval.get_symbol()-method is now passed to read_gdx_symol().
* Before it was always True, which means the missing values in the dataframe were always filled up with zeros.

## Technical changes:

* The arg_list: tuple in GDXEval.get_symbol() includes the fill_ts: bool variable.

## Breaking changes to input:

## Breaking changes to output:

## Manually updated tests:
