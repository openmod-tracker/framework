import warnings
from typer import Context
from typer import Option
from typing import Optional

from remix.framework.api.run import _get_default_run_remix_kwargs

from .main import program

warnings.filterwarnings('ignore')


default_kwargs = _get_default_run_remix_kwargs()

datadir = Option(
    default_kwargs["datadir"],
    help=(
        "Scenario root you want to run."
    )
)
scendir = Option(
    default_kwargs["scendir"],
    help=(
        "Path (relative to the datadir) to the scenario you want to run."
    )
)
resultdir = Option(
    default_kwargs["resultdir"],
    help=(
        "Path to write the results to."
    )
)
resultfile = Option(
    default_kwargs["resultfile"],
    help=(
        "Name for the resultsfile."
    )
)
lo = Option(
    default_kwargs["lo"],
    help=(
        "\"log option\" of GAMS; ensures that the output from GAMS will be "
        "visible in the terminal (`lo=3` will write out a log file)."
    )
)
names = Option(
    default_kwargs["names"],
    help=(
        "Give out actual variable names in case of error."
    )
)
postcalc = Option(
    default_kwargs["postcalc"],
    help=(
        "Run a post-calculation."
    )
)
roundts = Option(
    default_kwargs["roundts"],
    help=(
        "Automatically round after-comma digits in large profile files where "
        "necessary to successfully read them."
    )
)
keep = Option(
    default_kwargs["keep"],
    help=(
        "Instruct GAMS to keep the scratch directory (225a) after the run is "
        "finished."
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
    kwargs = {
        "datadir": datadir,
        "scendir": scendir,
        "resultdir": resultdir,
        "resultfile": resultfile,
        "lo": lo,
        "names": names,
        "postcalc": postcalc,
        "roundts": roundts,
        "keep": keep,
    }

    for arg in clikwargs.args:
        key, value = arg.strip("--").split("=")
        kwargs[key] = value

    run_remix(**kwargs)
