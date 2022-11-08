"""Interface for running REMix from Python."""
import os
import shutil
import sys
from subprocess import PIPE
from subprocess import Popen

from remix.framework import __gamscode__


class GAMSPathError(Exception):
    """Exeption for missing GAMS installation."""
    pass


default_run_remix_kwargs = {
    "datadir": "./",
    "resultdir": "./results",
    "scendir": "./",
    "resultfile": "remix",
    "lo": 3,
    "names": 0,
    "postcalc": 1,
    "roundts": 1,
    "keep": 0,
}

default_run_remix_help = {
    "datadir": "Root directory of scenario you want to run.",
    "scendir": "Path (relative to the datadir) to the scenario you want to run.",
    "resultdir": "Directory to write the results to.",
    "resultfile": "Name of the result file.",
    "lo": "'log option' of GAMS; ensures that the output from GAMS will be "
    "visible in the terminal (`lo=3`; `lo=4` will write out a log file).",
    "names": "Give out actual variable names in case of error.",
    "postcalc": "Run a post calculation.",
    "roundts": "Automatically round after-comma digits in large profile files where "
    "necessary to successfully read them.",
    "keep": "Instruct GAMS to keep the scratch directory (225a) after the run is "
    "finished.",
}


def _find_gams_pythonapi():
    # find out if gams is installed
    gams_exe = shutil.which("gams")
    if gams_exe is None:
        msg = (
            "GAMS has not been found in the user's path. Please make sure your "
            "environment variables are configured appropriately."
        )
        raise GAMSPathError(msg)

    gams_dir = os.path.dirname(gams_exe)

    pydir = os.path.split(os.path.split(os.path.realpath(sys.executable))[0])[0]
    # for GAMS Python to find the environment with REMix installed
    if os.getenv("GMSPYTHONHOME") is None:
        os.environ["GMSPYTHONHOME"] = pydir

    if os.getenv("GMSPYTHONLIB") is None:
        if os.name == "posix":
            pyver = f"{sys.version_info.major}.{sys.version_info.minor}"
            os.environ["GMSPYTHONLIB"] = os.path.join(
                pydir, "lib", f"libpython{pyver}.so"
            )
        else:
            pyver = f"{sys.version_info.major}{sys.version_info.minor}"
            os.environ["GMSPYTHONLIB"] = os.path.join(pydir, f"python{pyver}.dll")

    pyver = f"{sys.version_info.major}{sys.version_info.minor}"
    gamspy = os.path.join(gams_dir, "apifiles/Python/gams")
    gamspy_api = os.path.join(gams_dir, f"apifiles/Python/api_{pyver}")
    gamspy_api = f"{gams_dir}/apifiles/Python/api_{pyver}"
    # for GAMS Python to find its own Python modules
    pythonpath = os.getenv("PYTHONPATH")
    if pythonpath is None:
        os.environ["PYTHONPATH"] = os.pathsep.join([gamspy, gamspy_api])
    elif "apifiles/Python/gams" not in pythonpath:
        os.environ["PYTHONPATH"] = os.pathsep.join(
            [
                gamspy,
                gamspy_api,
                os.environ["PYTHONPATH"],
            ]
        )
    # for your environment Python to find the GAMS Python modules
    syspath = sys.path
    if gamspy not in syspath:
        sys.path.append(gamspy)

    if gamspy_api not in syspath:
        sys.path.append(gamspy_api)


def run_remix(**kwargs):
    """Run a REMix model.

    Args:
        datadir (str, optional): Path to the data directory. Defaults to "./".
        scendir (str, optional): Path to the scenario directory. Defaults to "./".
        resultdir (str, optional): Directory to write results to. Defaults to "./results".
        resultfile (str, optional): Name of results file. Defaults to "remix".
        lo (int, optional): GAMS log options, use :code:`lo=4` for terminal log file. Defaults to 3.
        names (int, optional): Write actual variable names in case of errors. Defaults to 0.
        postcalc (int, optional): Run post calculation. Defaults to 1.
        roundts (int, optional): Automatically round decimals in large files. Defaults to 1.
        keep (int, optional): Instruct GAMS to keep the scratch directory after the run is finished. Defaults to 0.
        **kwargs: Arbitrary keyword arguments.

    Returns:
        int: Get the result of the command line run_remix.gms call (subprocess.Popen.returncode)

    Example
    -------
    You can import the :code:`run_remix` method on the remix.framework level:

    >>> from remix.framework import run_remix

    """
    _find_gams_pythonapi()

    remix_parameters = default_run_remix_kwargs.copy()
    remix_parameters.update(**kwargs)
    sourcedir = os.path.join(__gamscode__, "source")
    remix_parameters.update({"sourcedir": sourcedir})

    if kwargs:
        for key, val in kwargs.items():
            remix_parameters[key] = val

    remix_call = ["gams", os.path.join(__gamscode__, "run_remix.gms")]
    gams_options = [
        "lo",
        "dumpopt",
        "action",
        "docfile",
        "logfile",
        "output",
        "optdir",
        "keep",
    ]

    for key, val in remix_parameters.items():
        if key in gams_options:
            remix_call.append(f"{key}={val}")
        else:
            remix_call.append(f"--{key}={val}")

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
