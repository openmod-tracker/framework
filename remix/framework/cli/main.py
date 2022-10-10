import sys
from importlib.metadata import entry_points
from typing import Optional

import typer

from remix.framework import __version__

program = typer.Typer()


def version_callback(value: bool):
    """Function to print the REMix version on :code:`remix --version` command.

    Args:
        value (bool): True, if flag --version is passed with remix command.

    Raises:
        typer.Exit: Quit the program after version output.
    """
    if value:
        print(f"REMix version: {__version__}")
        raise typer.Exit()


@program.callback()
def program_main(
    version: Optional[bool] = typer.Option(None, "--version", callback=version_callback)
):
    pass


def collect_remix_plugins():
    """Collect all installed entry points of group remix.plugins"""
    if sys.version_info < (3, 10):
        # entry_points works differently in python 3.10
        eps = entry_points()["remix.plugins"]
    else:
        eps = entry_points(group="remix.plugins")

    # load all entry points
    for ep in eps:
        program.command(
            name=ep.name,
            context_settings={
                "allow_extra_args": True,
                "ignore_unknown_options": True
            }
        )(ep.load())


    # run the program
    program()
