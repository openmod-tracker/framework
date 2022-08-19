import sys

from importlib.metadata import entry_points
from typing import Optional

import typer

from remix.core import __version__

program = typer.Typer()


def version_callback(value: bool):
    if value:
        print(f"REMix version: {__version__}")
        raise typer.Exit()


@program.callback()
def program_main(
    version: Optional[bool] = typer.Option(None, "--version", callback=version_callback)
):
    pass


def collect_remix_plugins():
    """Collect all installed entry points with group remix.plugins"""
    if sys.version_info < (3, 10):
        eps = entry_points()["remix.plugins"]
    else:
        eps = entry_points(group="remix.plugins")

    for ep in eps:
        program.command(name=ep.name)(ep.load())

    program()
