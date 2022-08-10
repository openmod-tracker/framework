import os
import typer
from typing import Optional
import petl
from halo import Halo
import warnings

from remix.core.tools.utilities import run_remix
from remix.core.cli.main import program

warnings.filterwarnings('ignore')

DEFAULT_OUTPUT = os.path.join(os.getcwd(), "inherited")
DEFAULT_REPORT = os.path.join(os.getcwd(), "report.yaml")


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

lo=3
names=0
postcalc=1
roundts=1
keep=0

@program.command(name="run")
def program_run(datadir: Optional[str] = datadir, scendir: Optional[str] = scendir,
                     resultdir: Optional[str] = resultdir, resultfile: Optional[str] = resultfile,
                     lo: Optional[int] = lo, names: Optional[int] = names,
                     postcalc: Optional[int] = postcalc, roundts: Optional[int] = roundts, keep: Optional[int] = keep):
    """
    Check if the .dat files in FILEPATH are valid REMix inputs.
    """
    run_remix(
        datadir=datadir, scendir=scendir, resultdir=resultdir,
        resultfile=resultfile, lo=lo, names=names, postcalc=postcalc,
        roundts=roundts, keep=keep
    )