import os
import typer
from typing import Optional
import petl
from halo import Halo
import warnings

from remix.core.cli.main import program
try:
    from remix.validation.package import DataPackage
except ImportError:
    DataPackage = None

warnings.filterwarnings('ignore')

DEFAULT_OUTPUT = os.path.join(os.getcwd(), "inherited")
DEFAULT_REPORT = os.path.join(os.getcwd(), "report.yaml")

filepath = typer.Argument(
    None, help="Filepath you want to validate, defaults to current working directory.")
model_version = typer.Option("latest", help="REMix version of the data.")
inheritance = typer.Option(
    False, help="Use this option if you want to get the inherited files")
yaml = typer.Option(
    False, help="Use this option if you want to get a YAML report")
inheritance_path = typer.Option(
    DEFAULT_OUTPUT, help="Output path of the validation report and files.")
report_path = typer.Option(
    DEFAULT_REPORT, help="Output path of the yaml report.")
scenario = typer.Option(None, help="Validate a specific scenario")
timeseries = typer.Option(True, help="Do validation of time series")
existence = typer.Option(
    True, help="Use if you want to see file existence in the output")


@program.command(name="validate")
def program_validate(filepath: Optional[str] = filepath, model_version: str = model_version,
                     inheritance: bool = inheritance, inheritance_path: str = inheritance_path,
                     scenario: Optional[str] = scenario, timeseries: bool = timeseries,
                     yaml: bool = yaml, report_path: str = report_path, existence: bool = existence):

    """
    Check if the .dat files in FILEPATH are valid REMix inputs.
    """
    if DataPackage is None:
        msg = "In order to use the validate action please install remix.validation."
        raise ModuleNotFoundError(msg)
    if filepath is None:
        filepath = os.getcwd()
    filepath = os.path.abspath(filepath)
    message_start = "Validating: "
    file_display = typer.style(f"{filepath}", fg=typer.colors.YELLOW)
    # typer.echo(message_start + file_display)
    spinner = Halo(text=message_start + file_display,
                   spinner="dots", color="yellow")
    spinner.start()
    datapackage = DataPackage(filepath, version=model_version)
    file_count = len(datapackage.scenarios["base"].arranged_files.values())
    if file_count <= 3:
        regular_message = f"It seems that you have only {file_count} .dat files, these are too little"
        zero_message = "There is no .dat files here, make sure you are in the right directory."
        message = regular_message if file_count != 0 else zero_message
        spinner.fail()
        typer.secho(message, fg=typer.colors.RED, bold=True)
        # TODO: Make abort message red
        raise typer.Abort()

    if inheritance:
        inheritance_path = inheritance_path
    else:
        inheritance_path = None

    # TODO: Accept arbitrary number of scenarios
    if scenario is not None:
        if scenario not in datapackage.scenarios.keys():
            message = f"The {scenario} scenario was not found."
            spinner.fail()
            raise typer.Abort()
        scenarios = [scenario]
    else:
        scenarios = None

    ignore_timeseries = not timeseries
    report = datapackage.validate(
        output_path=inheritance_path, selected=scenarios, ignore_timeseries=ignore_timeseries)
    spinner.succeed()
    if yaml:
        report.to_yaml(report_path)
    prev_invalid = False
    for number, scenario in enumerate(report.scenarios):
        if number != 1 and prev_invalid:
            typer.secho("")
        if scenario.valid:
            fg = typer.colors.YELLOW if len(scenario.errors) > 0 else typer.colors.GREEN
            prefix = "valid with warnings" if len(scenario.errors) > 0 else "valid"
        else:
            fg = typer.colors.RED
            prefix = "invalid"
        formated_prefix = typer.style(prefix, fg=fg, bold=True)
        name = typer.style(scenario.name, bold=True)
        typer.secho(f"# {'-'* len(scenario.name)}", bold=True)
        typer.echo(f"# {name}: {formated_prefix}")
        typer.secho(f"# {'-'* len(scenario.name)}", bold=True)

        if len(scenario.errors):
            typer.secho("")
            error_data = []
            for error in scenario.errors:
                error_data.append(
                    [
                        error.get("filename", ""),
                        error.code,
                        error.message
                    ]
                )
            typer.secho(
                    str(
                        petl.util.vis.lookall(
                            [["filename", "code", "message"]] + error_data,
                            vrepr=str,
                            style="simple"
                        )
                    )
                )
        for filename, content in scenario.files.items():
            present = "valid" if content["present"] else "not present"
            fg = typer.colors.GREEN if content["present"] else typer.colors.YELLOW

            if len([e for e in content["errors"] if not e.get("warning", False)]) > 0:
                present = "invalid"
                fg = typer.colors.RED

            if existence or (present == "invalid"):
                formated_present = typer.style(present, fg=fg, bold=True)
                styled_filename = typer.style(filename, bold=True)
                typer.secho(f"{'-'* len(filename)}", bold=True)
                typer.echo(f"{styled_filename}: {formated_present}")
                typer.secho(f"{'-'* len(filename)}", bold=True)

            if len(content["errors"]) > 0:
                prev_invalid = True
                typer.secho("")
                error_data = []
                for error in content["errors"]:
                    error_data.append(
                        [
                            error.get("rowPosition", ""),
                            error.get("fieldPosition", ""),
                            error.code,
                            error.message
                        ]
                    )
                typer.secho(
                    str(
                        petl.util.vis.lookall(
                            [["row", "column", "code", "message"]] + error_data,
                            vrepr=str,
                            style="simple"
                        )
                    )
                )
    raise typer.Exit()
#            for error in content["errors"]:
