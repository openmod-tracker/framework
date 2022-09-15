import warnings
from typer import Context
from typer import Option
from typing import Optional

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
):
    """Run the remix test cases."""
    kwargs = locals()
    try:
        import pytest
    except ImportError:        
        print('## pytest is not available. Please install remix with [dev] option.')
    else:
        print(__testingpath__)
        arg_list = []
        only_metrics = False
        for k, v in kwargs.items():
            if k == 'mode':
                if v == 'metrics':
                    only_metrics = True
            else:
                arg_list += ['--'+k, str(v)]
        
        
        if not only_metrics:
            print('\n\n============================== Running testcases ==============================\n')
            retcode = pytest.main(["-x", __testingpath__ + "/test_instances.py", "--mode", "solve"] + arg_list)
        print('\n\n========================== Checking testcase metrics ==========================\n')
        retcode = pytest.main(["-x", __testingpath__ + "/test_instances.py", "--mode", "metrics"] + arg_list)

