import warnings
from typer import Context
from typer import Option
from typing import Optional

from .main import program

warnings.filterwarnings('ignore')


datadir = Option(
    "./",
    help="Scenario root you want to run, defaults to current working directory."
)
scendir = Option(
    "./",
    help="Path (relative to the datadir) to the scenario you want to run, defaults to \"./\""
)
resultdir = Option(
    "./results",
    help="Path to write the results to, defaults to \"./results\""
)
resultfile = Option(
    "remix",
    help="Name for the resultsfile, defaults to \"remix\""
)
lo = Option(
    3,
    help=(
        "\"log option\" of GAMS; ensures that the output from GAMS will be "
        "visible in the terminal (`lo=3` will write out a log file), defaults"
        "3."
    )
)
names = Option(
    0,
    help=(
        "Give out actual variable names in case of error, defaults to 0 "
        "(False)."
    )
)
postcalc = Option(
    1,
    help="Run a post-calculation, defaults to 1 (True)."
)
roundts = Option(
    1,
    help=(
        "Automatically round after-comma digits in large profile files where "
        "necessary to successfully read them, defaults to 1 (True)."
    )
)
keep = Option(
    0,
    help=("Instruct GAMS to keep the scratch directory (225a) after the run "
          "is finished, defaults to zero (False)"
    )
)

def program_run(
    clikwargs: Context,
    datadir: Optional[str] = datadir, scendir: Optional[str] = scendir,
    resultdir: Optional[str] = resultdir,
    resultfile: Optional[str] = resultfile, lo: Optional[int] = lo,
    names: Optional[int] = names, postcalc: Optional[int] = postcalc,
    roundts: Optional[int] = roundts, keep: Optional[int] = keep
):
    """Run a remix model."""
    from remix.framework import run_remix
    kwargs = {}
    for arg in clikwargs.args:
        key, value = arg.strip("--").split("=")
        if key in program_run.__code__.co_varnames:
            msg = (
                f"You cannot use {key} without double dashes. Please write "
                f"\"--{key}={value}\" instead."
            )
            raise TypeError(msg)
        else:
            kwargs[key] = value

    run_remix(
        datadir=datadir, scendir=scendir, resultdir=resultdir,
        resultfile=resultfile, lo=lo, names=names,
        postcalc=postcalc, roundts=roundts, keep=keep, **kwargs
    )
