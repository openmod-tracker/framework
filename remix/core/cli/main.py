from typing import Optional

import typer

from remix.core import __version__

program = typer.Typer()


def version(value: bool):
    if value:
        typer.echo(__version__)
        raise typer.Exit()


@program.callback()
def program_main(
    version: Optional[bool] = typer.Option(None, "--version", callback=version)
):
    pass
