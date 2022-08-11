# collection of functions to evaluate REMix results
import os
from io import StringIO
from pathlib import Path

import numpy as np
import pandas as pd

try:
    import gamstransfer as gt
except (ModuleNotFoundError, ImportError):
    gt = None

from subprocess import PIPE
from subprocess import Popen

from remix.core import __gamscode__


def run_remix(
    remix_instance=None,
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
    if remix_instance is not None:
        datadir = os.path.abspath(remix_instance.config["system"]["dataDirectory"])
        resultdir = os.path.abspath(remix_instance.config["system"]["resultDirectory"])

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
    gams_options = ["lo", "dumpopt", "action", "docfile"]

    for key, val in remix_parameters.items():
        if key in gams_options:
            remix_call.append("{}={}".format(key, val))
        else:
            remix_call.append("--{}={}".format(key, val))

    cwd = os.getcwd()
    # os.chdir(os.path.abspath(self.config["system"]["modelDirectory"]))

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


def merge_dfs(df_list):
    """Function to merge list of Pandas DataFrames to one common DataFrame

    Args:
        df_list (list of pandas.DataFrames):
            list of Pandas DataFrames

    Returns:
        pandas.DataFrame: single Pandas DataFrame
    """
    if len(df_list) > 0:
        df_out = pd.concat(df_list, axis=0)
        df_out = df_out.groupby(level=list(range(df_out.index.nlevels))).agg("last")
        df_out = df_out.fillna(0).sort_index()
    else:
        df_out = pd.DataFrame()

    return df_out


def concat_ts(df_list):
    """Function to concatenate profiles from list of Pandas DataFrames

    Args:
        df_list (list):
            list of Pandas DataFrames

    Returns:
        pandas.DataFrame: single Pandas DataFrame
    """
    df_out = pd.DataFrame()

    if len(df_list) > 0:
        idx = pd.MultiIndex.from_tuples(np.concatenate([i.index for i in df_list]))
        col = df_list[0].columns
        data = np.concatenate([i.to_numpy() for i in df_list])
        df_out = pd.DataFrame(data=data, index=idx, columns=col).dropna().astype(float)

    return df_out


def read_dat(file):
    """Function to read *.dat files into Pandas DataFrames.

    Args:
        file (dat): *.dat file

    Returns:
        Pandas DataFrame (pandas.DataFrame): same content as the input *.dat file
    """
    if os.stat(file).st_size == 0:
        return None

    skiplines = []
    with open(file) as f:
        skiplines.extend(ln for ln, line in enumerate(f) if line.startswith("*"))
    df = pd.read_csv(file, sep=r"\s+", skiprows=skiplines)

    if isinstance(df.index, pd.RangeIndex):
        df = pd.read_csv(file, sep=r"\s+", skiprows=skiplines, header=None)
        df = df.set_index(list(df.columns))

    if isinstance(df.index, pd.MultiIndex):
        drop_index_levels = list(range(1, len(df.index.levels), 2))
        df.index = df.index.droplevel(drop_index_levels)

        for i in range(len(df.index.levels)):
            idx = df.index.levels[i].astype(str)
            df.index = df.index.set_levels(idx, level=i)

    return df


def to_dat(df, fname):
    """Function to transform Pandas DataFrames to *.dat files

    Args:
        df (pandas.DataFrame):
            Pandas DataFrame

        fname (str):
            file name; path to file the Pandas DataFrame is supposed to be written to
    """
    Path(fname).parent.mkdir(parents=True, exist_ok=True)
    df_out = df.copy()

    if isinstance(df_out.index, pd.MultiIndex):
        idx_gms = pd.Index(
            [" . ".join(map(str, df_out.iloc[i].name)) for i in range(len(df_out))]
        )
        df_out.set_index(idx_gms, inplace=True)

    with open(fname, "w") as outData:
        if not df.empty:
            outData.write(df_out.to_string(index_names=False, sparsify=False))
        else:
            outData.write("")


# monkey patching intended here?
pd.DataFrame.to_dat = to_dat


def get_limited_df(df, file, _logger=None):
    """
    Limit a DataFrame to 80,000 lines.

    Args:
        df (pandas.DataFrame): Original DataFrame from raw input data.
        file (str): Path of the input file
        _logger (_type_, optional): _description_. Defaults to None.

    Returns:
        pandas.DataFrame: Rounded data conform with the 80,000 lines limit of
        GAMS
    """
    for digits in [None, 4, 3, 2, 1, 0]:
        textbuf = StringIO()
        if digits is None:
            df_new = df
            df_new.to_csv(textbuf)
        else:
            df_new = df.round(digits)
            df_new.to_csv(textbuf)
        lmax = max([len(l) for l in textbuf.getvalue().splitlines()])
        if lmax < 80e3:
            if _logger is not None:
                _logger("Maximum line length {} for file {} - continuing".format(lmax, file))
            return df_new
        else:
            if _logger is not None:
                _logger("Maximum line length {} for file {} - automatic rounding to fewer digits".format(lmax, file))
    return df_new


def read_csv(file):
    """
    Read input data for a DataFrame from a .csv file.

    Note:
        This function expects that the index columns are empty.

    Args:
        file (str): Path to the file

    Returns:
        pandas.DataFrame: Pandas.DataFrame with the data stored from the .csv
        file.
    """
    if os.stat(file).st_size == 0:
        return None
    df = pd.read_csv(file)
    if len(df.columns) == 1:
        df = pd.read_csv(file, header=None)
        df[0] = df[0].astype(str)
        df = df.set_index(0)
    else:
        index_cols = [col for col in df.columns if "Unnamed" in col]
        index_length = len(index_cols)
        df = df.set_index(index_cols)
        df.index.names = [None] * index_length
    return df


def read_file(file):
    """
    Read input data for a DataFrame from a .csv or .dat file.

    Args:
        file (str): Path to the file

    Returns:
        pandas.DataFrame: Pandas.DataFrame with the data stored from the file.
    """
    if file.endswith(".csv"):
        df = read_csv(file)
    elif file.endswith(".dat"):
        df = read_dat(file)
    else:
        assert 1 == 0, "File extension not valid"
    return df


def build_timeseries_range(as_list=False):
    """
    Build a list for the timesteps of the REMix model.

    Args:
        as_list (bool, optional): Get the timeseries as list. Defaults to False.

    Returns:
        list: Timesteps from 1 through 8760
    """
    if as_list:
        steps = [["t{}".format(str(n).zfill(4))] for n in range(1, 8761)]
    else:
        steps = ["t{}".format(str(n).zfill(4)) for n in range(1, 8761)]
    return steps


def read_remix_gdx_all(gdx_path):
    """Function to read in *.gdx file into dictionary of Pandas DataFrames with GAMS Transfer

    Args:
        gdx_path (str):
            path to result.gdx file

    Returns:
        dictionary of Pandas DataFrames: in shape to run with REMix evaluation scripts
    """
    if gt is None:
        msg = "You need to install gamstransfer to read .gdx files."
        raise ImportError(msg)
    gt_container = gt.Container(gdx_path)
    results = {}
    for gdx_symbol in gt_container.data.keys():
        if gt_container.data[gdx_symbol].records is not None:
            df = read_remix_gdx_symbol(gt_container, gdx_symbol)

            results[gdx_symbol] = df

    return results


def read_remix_gdx_symbol(gt_container, gdx_symbol):
    """Function to read in gdx files into Pandas DataFrames with GAMS Transfer

    Args:
        gt_container (GamsTransfer container):
            example: gt_container = gamstransfer.Container("results.gdx")

        gdx_symbol (str):
            string of gdx_symbol in REMix model output, e.g. "converter_caps", "commodity_balance", ...

    Returns:
        Pandas DataFrame: in shape to run with REMix evaluation scripts
    """

    df = gt_container.data[gdx_symbol].records.copy()
    df = df.rename(columns={col: "_".join(col.split("_")[:-1]) for col in df.columns if "_" in col})
    df = df.set_index(df.columns.to_list()[:-1])

    if "timeModel" in df.index.names and "timeModel" in gt_container.data:
        lvl_pre = list(range(len(df.index.names))[:df.index.names.index("timeModel")])
        lvl_time = [df.index.names.index("timeModel")]
        lvl_post = list(range(len(df.index.names))[df.index.names.index("timeModel"):][1:])
        lvl_reorder = lvl_time + lvl_pre + lvl_post

        timeidx = pd.Index(gt_container.data["timeModel"].records["uni_0"].cat.categories.values)
        mi = pd.MultiIndex.from_product([timeidx, df.index.droplevel(lvl_time).unique().to_list()])

        mi_time = mi.get_level_values(0)
        mi_sub = pd.MultiIndex.from_tuples(mi.get_level_values(1))

        idx_new = pd.MultiIndex.from_arrays([mi_time] + [mi_sub.get_level_values(i) for i in range(len(mi_sub.levels))])
        idx_new = idx_new.reorder_levels(lvl_reorder)
        idx_new.names = df.index.names
        df = df.reindex(idx_new).fillna(0)

    return df
