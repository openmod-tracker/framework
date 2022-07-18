# collection of functions to evaluate REMix results
import numpy as np
import pandas as pd
import os
from pathlib import Path
import gamstransfer as gt
from subprocess import Popen, PIPE

def merge_dfs(df_list):
    """Function to merge list of Pandas DataFrames to one common DataFrame

    Args:
        df_list (list of pd.DataFrames):
            list of Pandas DataFrames

    Returns:
        pd.DataFrame: single Pandas DataFrame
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
        df_list (list of pd.DataFrame):
            list of Pandas DataFrames

    Returns:
        pd.DataFrame: single Pandas DataFrame
    """
    df_out = pd.DataFrame()

    if len(df_list) > 0:
        idx = pd.MultiIndex.from_tuples(np.concatenate([i.index for i in df_list]))
        col = df_list[0].columns
        data = np.concatenate([i.to_numpy() for i in df_list])
        df_out = pd.DataFrame(data=data, index=idx, columns=col).dropna().astype(float)

    return df_out


def read_dat(self, file):
    """Function to read *.dat files into Pandas DataFrames.

    Args:
        file (dat): *.dat file

    Returns:
        Pandas DataFrame (pd.DataFrame): same content as the input *.dat file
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
        df = self.__remove_index_names(df)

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
        df (pd.DataFrame):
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
            instruction to automatically round after-comma digits in large profile files where necessary to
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

    remix_call = ["gams", "run_remix.gms"]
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


def read_remix_gdx_all(gdx_path, with_defaults_time=True):
    """Function to read in *.gdx file into dictionary of Pandas DataFrames with GAMS Transfer

    Args:
        gdx_path (str):
            path to result.gdx file

        with_defaults_time (bool):
            get dataframes including the default values (0.0) in all time series

    Returns:
        dictionary of Pandas DataFrames: in shape to run with REMix evaluation scripts
    """
    # symbols containing time series
    ts_symbols = [
        "commodity_balance", "marginals_sourcesink_profile",
        "storage_flows", "storage_level_out"
    ]

    gt_container = gt.Container(gdx_path)
    results = {}
    if with_defaults_time:
        # get the timesteps of some timeModel column (how to improve this)
        snapshots = gt_container.data["commodity_balance"].records[
            "timeModel_0"
        ].cat.categories.values
    for gdx_symbol in gt_container.data.keys():
        if gt_container.data[gdx_symbol].records is not None:
            if with_defaults_time and gdx_symbol in ts_symbols:
                df = read_remix_gdx_symbol(
                    gt_container, gdx_symbol,
                    with_defaults_time, snapshots
                )
            else:
                df = read_remix_gdx_symbol(gt_container, gdx_symbol)

            results[gdx_symbol] = df

    return results


def read_remix_gdx_symbol(gt_container, gdx_symbol, with_defaults_time=False, snapshots=[]):
    """Function to read in gdx files into Pandas DataFrames with GAMS Transfer

    Args:
        gt_container (GamsTransfer container):
            example: gt_container = gamstransfer.Container("results.gdx")

        gdx_symbol (str):
            string of gdx_symbol in REMix model output, e.g. "converter_caps", "commodity_balance", ...

        with_defaults_time (bool):
            get a dataframe including the default values (0.0) in time series

        snapshots (ndarray):
            the array of all timesteps available in the data

    Returns:
        Pandas DataFrame: in shape to run with REMix evaluation scripts
    """
    df = gt_container.data[gdx_symbol].records.copy()
    df = df.rename(
        columns={col: "_".join(col.split("_")[:-1]) for col in df.columns if "_" in col}
    )
    # get the unique column combinations except the timeModel and value
    if with_defaults_time:
        cols = df.columns.to_list()[1:-1]
        combinations = df[cols].drop_duplicates()

    df = df.set_index(df.columns.to_list()[:-1])

    if with_defaults_time:
        idx = pd.IndexSlice
        missing_entries = None
        for combination in combinations.values:
            # search for the existing snapshots of the particular combination
            snaps = df.loc[
                idx[
                    :, combination[0], combination[1], combination[2],
                    combination[3]
                ]
            ].index.to_numpy()
            # if existing snapshots for this combination are fewer than all snapshots
            if snaps.size < snapshots.size:
                # compare both arrays
                search = np.searchsorted(snaps, snapshots)
                if search[-1] == snaps.size:
                    # if the last snapshot is not missing, take the last
                    # n last snapshots from all snapshots instead of from the
                    # existing ones of this combination
                    start = search[search < snaps.size]
                    end = search[search == snaps.size]
                    snaps = np.r_[snaps[start], snapshots[-end.size:]]
                else:
                    snaps = snaps[search]

                # filter for missing data
                missing = snapshots[snaps != snapshots]
                # append timeModel column to the left of other columns
                new_data = np.c_[missing, np.tile(combination, (missing.size, 1))]

                if missing_entries is None:
                    # assign missing entries to first dataset
                    missing_entries = new_data
                else:
                    # append more rows below existing missing entries
                    missing_entries = np.r_[missing_entries, new_data]

        # save new indices in DataFrame and append to existing df
        df2 = pd.DataFrame(index=missing_entries)
        df2["value"] = 0
        df = pd.concat([df, df2]).sort_index()

    return df

