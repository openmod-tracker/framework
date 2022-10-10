import subprocess as sp
import pytest
import glob
import re
import os
from pathlib import Path
import sys
def pytest_generate_tests(metafunc):
    if 'tutorial_path' in metafunc.fixturenames:
        tutorials = glob.glob(r"tutorials/*")
        tutorials = [tut for tut in tutorials if bool(re.search("tutorial_\d\d",tut))]
        metafunc.parametrize('tutorial_path', tutorials)

def test_tutorial_run(tutorial_path):
    working_directory = os.getcwd()
    parts = glob.glob(f"{tutorial_path}/*.py")
    run_part = Path([part for part in parts if "run" in part][0]).as_posix().split("/")[-1]
    os.chdir(tutorial_path)
    callstring = f"python {run_part}"
    return_code = sp.run(["python", run_part]).returncode
    os.chdir(working_directory)
    assert return_code == 0