import warnings
from typing import Optional

from typer import Context
from typer import Option

from remix.framework import run_remix  # If we don't import it here is hard to test
from remix.framework.api.run import default_run_remix_help
from remix.framework.api.run import default_run_remix_kwargs

warnings.filterwarnings('ignore')

typer_args = {}
for key in default_run_remix_kwargs:
    typer_args[key] = Option(
        default_run_remix_kwargs[key],
        help=default_run_remix_help[key]
    )


def program_run(
    gamskwargs: Context,
    datadir: Optional[str] = typer_args["datadir"],
    scendir: Optional[str] = typer_args["scendir"],
    resultdir: Optional[str] = typer_args["resultdir"],
    resultfile: Optional[str] = typer_args["resultfile"],
    lo: Optional[int] = typer_args["lo"],
    names: Optional[int] = typer_args["names"],
    postcalc: Optional[int] = typer_args["postcalc"],
    roundts: Optional[int] = typer_args["roundts"],
    keep: Optional[int] = typer_args["keep"],
):
    """Run a remix model."""
    kwargs = locals()


    for arg in gamskwargs.args:
        key, value = arg.strip("--").split("=")
        kwargs[key] = value

    del kwargs["gamskwargs"]

    run_remix(**kwargs)