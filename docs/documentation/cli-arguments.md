---
title: Command-Line Interface
lang: en-US
---

(cli_label)=

# Command-Line Interface (CLI)

It is possible to run REMix models directly from the datafiles with a command-line interface (CLI) without the Python API with the command `remix run`.
Most frequently required **REMix arguments** are listed in the table below, for **GAMS core** arguments refer to the link at the end of this page.
You can find more information on the `run` parameters in the documentation of the function {meth}`remix.framework.api.run.run_remix`.
Boolean values are to be provided with `1` (`True`) and `0` (`False`).

```bash
remix run <argument>
```

| argument | meaning |
|:-------- |:------- |
| `--help` | Overview on optional keywords for CLI |
| `--datadir=...` | Base data directory |
| `--scendir=...` | Path to the scenario to calculate, relative to the `--datadir` path |
| `--crossover=...` | Run the optimization with crossover (1) or without crossover (0, default) |
| `--keep=...` | Keep the scratch directory (e.g. `/225a`) containing files used for the optimization run (usually deleted after a model run), default 0 |
| `--timestart=...` | First time step for the optimization, default 1 |
| `--timeend=...` | Last time step for the optimization, default 8760 |
| `--equlist=...` | Write all equations with all variables in the output remix.lst file, can be helpful for model debugging |
| `--gdx_mipconverter=...` | Write the MIP features for converters into the results file |
| `--gdx_mipstorage=...` | Write the MIP features for storages into the results file |

```{note}
For the available command line arguments for GAMS core parameters please refer to the [GAMS documentation](https://www.gams.com/latest/docs/UG_GamsCall.html#UG_GamsCall_ListOfCommandLineParameters).
```
