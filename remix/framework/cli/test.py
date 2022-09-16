import warnings
from typer import Context
from typer import Option, Exit
from typing import Optional
import os

from .main import program

from remix.framework.api.test import default_test_remix_help
from remix.framework.api.test import default_test_remix_kwargs
from remix.framework import __testingpath__

warnings.filterwarnings('ignore')

typer_args = {}
for key in default_test_remix_kwargs:
    typer_args[key] = Option(
        default_test_remix_kwargs[key],
        help=default_test_remix_help[key]
    )

def program_test(
    specific: Optional[str] = typer_args["specific"],
    mode: Optional[str] = typer_args["mode"],
    junitxml: Optional[str] = typer_args["junitxml"],
    keep: Optional[int] = typer_args["keep"],
    workers: Optional[int] = typer_args["workers"],
    timelimit: Optional[int] = typer_args["timelimit"]
):
    """Run the remix test cases. Requires [dev] dependencies."""
    kwargs = locals()
    try:
        import pytest
    except ImportError:        
        print('## pytest is not available. Please install remix with [dev] option.')
        raise Exit(code=1)
    if not os.path.exists(__testingpath__ + "/test_instances.py"):
        print('## Test files were not found, please setup your development environment.')
        raise Exit(code=1)
    else:
        arg_list = []
        for k, v in kwargs.items():
            if os.name == 'nt' and k == 'workers':
                continue
            else:
                arg_list += ['--'+k, str(v)]

        retcode = pytest.main(["-x", __testingpath__ + "/test_instances.py"] + arg_list)

