import warnings
from typing import Optional

import typer

from remix.core.cli.main import program
from remix.core.tools.utilities import run_remix

warnings.filterwarnings('ignore')


datadir = typer.Option(
    "./",
    help="Scenario root you want to run, defaults to current working directory."
)
scendir = typer.Option(
    "./",
    help="Path (relative to the datadir) to the scenario you want to run, defaults to \"./\""
)
resultdir = typer.Option(
    "./results",
    help="Path to write the results to, defaults to \"./results\""
)
resultfile = typer.Option(
    "./remix",
    help="Name for the resultsfile, defaults to \"remix\""
)
docfile = typer.Option(
    None,
    help="???"  # TODO
)
lo = typer.Option(
    4,
    help=(
        "\"log option\" of GAMS; ensures that the output from GAMS will be "
        "visible in the terminal (`lo=4` will write out a log file), defaults"
        "4."
    )
)
names = typer.Option(
    0,
    help=(
        "Give out actual variable names in case of error, defaults to 0 "
        "(False)."
    )
)
postcalc = typer.Option(
    1,
    help="Run a post-calculation, defaults to 1 (True)."
)
roundts = typer.Option(
    1,
    help=(
        "Automatically round after-comma digits in large profile files where "
        "necessary to successfully read them, defaults to 1 (True)."
    )
)
keep = typer.Option(
    0,
    help="???"  # TODO
)


@program.command(name="run")
def program_run(
    datadir: Optional[str] = datadir, scendir: Optional[str] = scendir,
    resultdir: Optional[str] = resultdir,
    resultfile: Optional[str] = resultfile,
    docfile: Optional[str] = docfile, lo: Optional[int] = lo,
    names: Optional[int] = names, postcalc: Optional[int] = postcalc,
    roundts: Optional[int] = roundts, keep: Optional[int] = keep
):
    """
    Run a single REMix model instance.
    """
    run_remix(
        datadir=datadir, scendir=scendir, resultdir=resultdir,
        resultfile=resultfile, docfile=docfile, lo=lo, names=names,
        postcalc=postcalc, roundts=roundts, keep=keep
    )
