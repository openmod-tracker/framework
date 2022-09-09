"""Collection of functions to evaluate REMix results"""
import os
from io import StringIO
from pathlib import Path

import numpy as np
import pandas as pd

try:
    import gamstransfer as gt
except ModuleNotFoundError:
    gt = None
    from remix.framework.api.run import _find_gams_pythonapi

    _find_gams_pythonapi()
    import gamstransfer as gt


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
    with open(file, "r", encoding="utf-8") as _file:
        skiplines.extend(ln for ln, line in enumerate(_file) if line.startswith("*"))
    dataframe = pd.read_csv(file, sep=r"\s+", skiprows=skiplines)

    if isinstance(dataframe.index, pd.RangeIndex):
        dataframe = pd.read_csv(file, sep=r"\s+", skiprows=skiplines, header=None)
        dataframe = dataframe.set_index(list(dataframe.columns))

    if isinstance(dataframe.index, pd.MultiIndex):
        drop_index_levels = list(range(1, len(dataframe.index.levels), 2))
        dataframe.index = dataframe.index.droplevel(drop_index_levels)

        for i, _ in enumerate(dataframe.index.levels):
            idx = dataframe.index.levels[i].astype(str)
            dataframe.index = dataframe.index.set_levels(idx, level=i)
    elif len(dataframe.index) == 0 and len(dataframe.columns) == 3:
        # Special case of a map with one item
        dataframe = pd.read_csv(file, sep=r"\s+", skiprows=skiplines, header=None)
        dataframe = dataframe.set_index([0, 2])
        dataframe.index.names = [None, None]
        dataframe = pd.DataFrame(index=dataframe.index)

    return dataframe


def to_dat(dataframe, fname):
    """Function to transform Pandas DataFrames to *.dat files

    Args:
        dataframe (pandas.DataFrame):
            Pandas DataFrame

        fname (str):
            file name; path to file the Pandas DataFrame is supposed to be written to
    """
    Path(fname).parent.mkdir(parents=True, exist_ok=True)
    df_out = dataframe.copy()

    if isinstance(df_out.index, pd.MultiIndex):
        idx_gms = pd.Index(
            [" . ".join(map(str, df_out.iloc[i].name)) for i in range(len(df_out))]
        )
        df_out.set_index(idx_gms, inplace=True)

    with open(fname, "w", encoding="utf-8") as out_data:
        if not dataframe.empty:
            out_data.write(df_out.to_string(index_names=False, sparsify=False))
        else:
            if not len(dataframe.index) == 0 and len(dataframe.columns) == 0:
                if len(dataframe.index) > 0 and len(dataframe.columns) == 0:
                    setlist = dataframe.index.tolist()
                    if isinstance(setlist[0], tuple):
                        setlist = [" . ".join(i) for i in setlist]
                    for element in setlist:
                        out_data.write(str(element) + "\n")
                elif len(dataframe.index) == 0:
                    setlist = dataframe.columns.tolist()
                    if isinstance(setlist[0], tuple):
                        setlist = [" . ".join(i) for i in setlist]
                    for element in setlist:
                        out_data.write(str(element) + "\n")


# monkey patching intended here?
pd.DataFrame.to_dat = to_dat


def get_limited_df(dataframe, file, _logger=lambda x: None):
    """
    Limit a DataFrame to 80,000 lines.

    Args:
        dataframe (pandas.DataFrame): Original DataFrame from raw input data.
        file (str): Path of the input file
        _logger (_type_, optional): _description_. Defaults to None.

    Returns:
        pandas.DataFrame: Rounded data conform with the 80,000 lines limit of
        GAMS
    """
    for digits in [None, 4, 3, 2, 1, 0]:
        textbuf = StringIO()
        if digits is None:
            df_new = dataframe
            df_new.to_csv(textbuf)
        else:
            df_new = dataframe.round(digits)
            df_new.to_csv(textbuf)
        lmax = max(len(l) for l in textbuf.getvalue().splitlines())
        if lmax < 80e3:
            _logger(f"Maximum line length {lmax} for file {file} - continuing")
        else:
            _logger(
                f"Maximum line length {lmax} for file {file} - \
                        automatic rounding to fewer digits"
            )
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
    dataframe = pd.read_csv(file)
    if len(dataframe.columns) == 1:
        dataframe = pd.read_csv(file, header=None)
        dataframe[0] = dataframe[0].astype(str)
        dataframe = dataframe.set_index(0)
        if all(" . " in s for s in list(dataframe.index)):
            # this seems to be a map
            dataframe.index = pd.MultiIndex.from_tuples(
                [tuple(s.split(" . ")) for s in dataframe.index]
            )

    else:
        index_cols = [col for col in dataframe.columns if "Unnamed" in col]
        index_length = len(index_cols)
        # Turn the indexes into strings (?) performance penalty?

        dataframe = dataframe.set_index(index_cols)
        dataframe.index.names = [None] * index_length
        length = len(dataframe.index.levels)
        for i in range(length):
            idx = dataframe.index.levels[i].astype(str)
            dataframe.index = dataframe.index.set_levels(idx, level=i)
    return dataframe


def read_file(file):
    """
    Read input data for a DataFrame from a .csv or .dat file.

    Args:
        file (str): Path to the file

    Returns:
        pandas.DataFrame: Pandas.DataFrame with the data stored from the file.
    """
    if file.endswith(".csv"):
        dataframe = read_csv(file)
    elif file.endswith(".dat"):
        dataframe = read_dat(file)
    else:
        raise TypeError("File extension not valid")
    return dataframe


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
    gt_container = gt.Container(gdx_path)
    results = {}
    for gdx_symbol in gt_container.data.keys():
        if gt_container.data[gdx_symbol].records is not None:
            dataframe = read_remix_gdx_symbol(gt_container, gdx_symbol)

            results[gdx_symbol] = dataframe

    return results


def read_remix_gdx_symbol(gt_container, gdx_symbol):
    """Function to read in gdx files into Pandas DataFrames with GAMS Transfer

    Args:
        gt_container (GamsTransfer container):
            example: gt_container = gamstransfer.Container("results.gdx")

        gdx_symbol (str):
            string of gdx_symbol in REMix model output, e.g. "converter_caps"

    Returns:
        Pandas DataFrame: in shape to run with REMix evaluation scripts
    """

    dataframe = gt_container.data[gdx_symbol].records.copy()
    dataframe = dataframe.rename(
        columns={
            col: "_".join(col.split("_")[:-1])
            for col in dataframe.columns
            if "_" in col
        }
    )
    dataframe = dataframe.set_index(dataframe.columns.to_list()[:-1])

    if "timeModel" in dataframe.index.names and "timeModel" in gt_container.data:
        lvl_pre = list(
            range(len(dataframe.index.names))[
                : dataframe.index.names.index("timeModel")
            ]
        )
        lvl_time = [dataframe.index.names.index("timeModel")]
        lvl_post = list(
            range(len(dataframe.index.names))[
                dataframe.index.names.index("timeModel") :
            ][1:]
        )
        lvl_reorder = lvl_time + lvl_pre + lvl_post

        timeidx = pd.Index(
            gt_container.data["timeModel"].records["uni_0"].cat.categories.values
        )
        multiindex = pd.MultiIndex.from_product(
            [timeidx, dataframe.index.droplevel(lvl_time).unique().to_list()]
        )

        mi_time = multiindex.get_level_values(0)
        mi_sub = pd.MultiIndex.from_tuples(multiindex.get_level_values(1))

        idx_new = pd.MultiIndex.from_arrays(
            [mi_time] + [mi_sub.get_level_values(i) for i in range(len(mi_sub.levels))]
        )
        idx_new = idx_new.reorder_levels(lvl_reorder)
        idx_new.names = dataframe.index.names
        dataframe = dataframe.reindex(idx_new).fillna(0)

    return dataframe
