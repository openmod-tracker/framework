import os
import sys
import shutil
from subprocess import PIPE
from subprocess import Popen

from remix.core import __gamscode__

class GAMSPathError(Exception):
    pass


def find_gams_pythonapi():

    # find variables
    gams_exe = shutil.which("gams")
    if gams_exe is None:
        msg = (
            "GAMS has not been found in the user's path. Please make sure your "
            "environment variables are configured appropriately."
        )
        raise GAMSPathError(msg)

    gams_dir = os.path.dirname(gams_exe)

    pydir = sys.prefix
    pyver = f"{sys.version_info.major}{sys.version_info.minor}"

    if os.getenv("GMSPYTHONHOME") is None:
        os.environ["GMSPYTHONHOME"] = pydir

    if os.getenv("GMSPYTHONLIB") is None:
        os.environ["GMSPYTHONLIB"] = f"{pydir}/python{pyver}.dll"

    pythonpath = os.getenv("PYTHONPATH")
    if pythonpath is None:
        os.environ["PYTHONPATH"] = os.pathsep.join([
            f"{gams_dir}/apifiles/Python/gams",
            f"{gams_dir}/apifiles/Python/api_{pyver}"
        ])
    elif f"apifiles/Python/gams" not in pythonpath:
        os.environ["PYTHONPATH"] = os.pathsep.join([
            f"{gams_dir}/apifiles/Python/gams",
            f"{gams_dir}/apifiles/Python/api_{pyver}",
            os.environ["PYTHONPATH"],
        ])


def run_remix(
    datadir="./data",
    resultdir="./results",
    scendir=".",
    resultfile="remix",
    lo=3,
    names=0,
    postcalc=1,
    roundts=1,
    keep=0,
    **kwargs,
):
    """Function to run REMix model

    Args:

        scendir (str):
            instruction to look for *.dat files in a specific directory

        resultdir (str):
            path to results directory relative to model_dir

        resultfile (str):
            name of results file

        lo (int):
            "log option" of GAMS; ensures that the output from GAMS will be visible in the terminal (`lo=4` will write
            out a log file)

        names (bool):
            instruction to give out actual variable names in case of error

        postcalc (bool):
            instruction to do a post-calculation

        roundts (bool):
            instruction to automatically round after-comma digits in large profile files where necessary to
            successfully read them in

    Examples:
        run_remix_model(modeldir="../..", datadir="./data", resultdir="./results", resultfile="results", names=1)
    """
    find_gams_pythonapi()
    sourcedir = os.path.join(__gamscode__, 'source')
    remix_parameters = {
        "datadir": datadir,
        "scendir": scendir,
        "resultdir": resultdir,
        "resultfile": resultfile,
        "sourcedir": sourcedir,
        "lo": lo,
        "roundts": roundts,
        "names": names,
        "postcalc": postcalc,
        "keep": keep,
    }

    if kwargs:
        for key, val in kwargs.items():
            remix_parameters[key] = val

    remix_call = ["gams", f"{__gamscode__}run_remix.gms"]
    gams_options = ["lo", "dumpopt", "action"]

    for key, val in remix_parameters.items():
        if key in gams_options:
            remix_call.append("{}={}".format(key, val))
        else:
            remix_call.append("--{}={}".format(key, val))

    cwd = os.getcwd()

    try:
        process = Popen(remix_call, stdout=PIPE)
    except process.returncode != 0:
        return process.returncode

    os.chdir(cwd)

    # Poll process.stdout to show stdout live
    while True:
        output = process.stdout.readline()
        if process.poll() is not None:
            break
        if output:
            print(output.strip().decode("ascii"))

    # success
    return process.returncode
