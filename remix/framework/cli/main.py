from typing import Optional
from typer.models import CommandInfo
import typer
import pkg_resources

from remix.framework import __version__

program = typer.Typer()

CLI_PLUGINS = {
            entry_point.name: entry_point.load()
            for entry_point in pkg_resources.iter_entry_points("remix.plugins")
        }

for name, entry_point in CLI_PLUGINS.items():
    program.registered_commands.append(CommandInfo(name=name, callback=entry_point, context_settings={
                "allow_extra_args": True,
                "ignore_unknown_options": True
            }))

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



