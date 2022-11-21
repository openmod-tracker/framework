import warnings
from typing import Optional

from typer import Context
from typer import Option

from remix.framework.api.transform import transform_dataset  # If we don't import it here is hard to test
from remix.framework.api.transform import default_transform_remix_kwargs
from remix.framework.api.transform import default_transform_remix_help

warnings.filterwarnings("ignore")

typer_args = {
    key: Option(default_transform_remix_kwargs[key], help=default_transform_remix_help[key])
    for key in default_transform_remix_kwargs
}

def program_transform(
    gamskwargs: Context,
    datadir: Optional[str] = typer_args["datadir"],
    outputdir: Optional[str] = typer_args["outputdir"],
    outformat: Optional[str] = typer_args["outformat"],
    mapformat: Optional[str] = typer_args["mapformat"],
    profileformat: Optional[str] = typer_args["profileformat"],
    indexnames: Optional[int] = typer_args["indexnames"],
    supportsets: Optional[int] = typer_args["supportsets"],
    frictionless: Optional[int] = typer_args["frictionless"],
):
    """Transform a remix datasetformat."""
    kwargs = locals()

    for arg in gamskwargs.args:
        key, value = arg.strip("--").split("=")
        kwargs[key] = value

    del kwargs["gamskwargs"]
    indexnames = kwargs.pop("indexnames")
    indexnames = True if indexnames == "1" else False
    supportsets = kwargs.pop("supportsets")
    supportsets = True if supportsets == "1" else False
    frictionless = kwargs.pop("frictionless")
    frictionless = True if frictionless == "1" else False

    transform_dataset(indexnames=indexnames, supportsets=supportsets, frictionless=frictionless, **kwargs)
