import typer
from typing import Optional
import pkg_resources

program = typer.Typer()

# try:
#     VERSION = pkg_resources.get_distribution("remix.validation")
# except pkg_resources.DistributionNotFound:
#     VERSION = "development"


def version(value: bool):
    if value:
        # typer.echo(VERSION)
        raise typer.Exit()


@program.callback()
def program_main(
    version: Optional[bool] = typer.Option(None, "--version", callback=version)
):
    pass
