# collection of functions to evaluate REMix results
import numpy as np
import pandas as pd
from pathlib import Path
import os
from subprocess import Popen, PIPE
import gamstransfer as gt


def merge_dfs(df_list):
    if len(df_list) > 0:
        df_out = pd.concat(df_list, axis=0)
        df_out = df_out.groupby(level=list(range(df_out.index.nlevels))).agg("last")
        df_out = df_out.fillna(0).sort_index()
    else:
        df_out = pd.DataFrame()
    return df_out


def concat_ts(df_list):
    df_out = pd.DataFrame()
    if len(df_list) > 0:
        idx = pd.MultiIndex.from_tuples(np.concatenate([i.index for i in df_list]))
        col = df_list[0].columns
        data = np.concatenate([i.to_numpy() for i in df_list])
        df_out = pd.DataFrame(data=data, index=idx, columns=col).dropna().astype(float)
    return df_out


def to_dat(df, fname):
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


pd.DataFrame.to_dat = to_dat


def run_remix_model(
    modeldir: str,
    datadir: str,
    scendir=".",
    resultdir="./results",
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
        modeldir (str):
            relative or absolute path to REMix model directory

        datadir (str):
            path to data directory relative to model_dir

        scendir (str):
            instruction to look for *.dat files in a specific directory

        resultdir (str):
            path to results directory relative to model_dir

        resultfile (str):
            name of results file

        lo (int):
            "log option" of GAMS; ensures that the output from GAMS will be visible in the terminal (`lo=4` will write
            out a log file)

        names (binary):
            instruction to give out actual variable names in case of error

        postcalc (binary):
            instruction to do a post-calculation

        roundts (binary):
            instruction to automatically round after-comma digits in large time series files where necessary to
            successfully read them in

    example usage:
        run_remix_model(modeldir="../..", datadir="./data", resultdir="./results", resultfile="results", names=1)
    """
    remix_parameters = {
        "datadir": os.path.abspath(datadir),
        "scendir": scendir,
        "resultdir": os.path.abspath(resultdir),
        "resultfile": resultfile,
        "lo": lo,
        "roundts": roundts,
        "names": names,
        "postcalc": postcalc,
        "keep": keep,
    }

    if kwargs:
        for key, val in kwargs.items():
            remix_parameters[key] = val

    remix_call = ["gams", "run_miso.gms"]
    gams_options = ["lo", "dumpopt", "action"]

    for key, val in remix_parameters.items():
        if key in gams_options:
            remix_call.append("{}={}".format(key, val))
        else:
            remix_call.append("--{}={}".format(key, val))

    cwd = os.getcwd()
    os.chdir(os.path.abspath(modeldir))

    try:
        process = Popen(remix_call, stdout=PIPE)
    except process.returncode == 0:
        os.chdir(cwd)

    os.chdir(cwd)

    # Poll process.stdout to show stdout live
    while True:
        output = process.stdout.readline()
        if process.poll() is not None:
            break
        if output:
            print(output.strip().decode("ascii"))


def read_remix_gdx_all(gdx_path):
    """Function to read in *.gdx file into dictionary of Pandas DataFrames with GAMS Transfer

    Args:
        gdx_path (str):
            path to result.gdx file

    Returns:
        dictionary of Pandas DataFrames: in shape to run with REMix evaluation scripts
    """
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
    df = df.rename(
        columns={col: "_".join(col.split("_")[:-1]) for col in df.columns if "_" in col}
    )
    df = df.set_index(df.columns.to_list()[:-1])

    return df
