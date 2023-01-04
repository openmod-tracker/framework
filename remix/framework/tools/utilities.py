# collection of functions to evaluate REMix results
import os
import warnings
from collections.abc import Mapping
from copy import deepcopy
from io import StringIO
from pathlib import Path
from types import FunctionType
from typing import Union

import numpy as np
import pandas as pd

PROFILEIDS = ["profile", "timeseries"]

try:
    import gamstransfer as gt
except ModuleNotFoundError:
    gt = None
    from remix.framework.api.run import _find_gams_pythonapi

    _find_gams_pythonapi()
    import gamstransfer as gt


def merge_dfs(df_list: list):
    """Merge list of pandas.DataFrames to one common DataFrame.

    Parameters
    ----------
    df_list : list of pandas.DataFrames
        list of pandas.DataFrames.

    Returns
    -------
    pandas.DataFrame
        single pandas.DataFrame.
    """
    if len(df_list) > 0:
        df_out = pd.concat(df_list, axis=0)
        df_out.index.names = df_list[0].index.names
        df_out = df_out.groupby(level=list(range(df_out.index.nlevels))).agg("last")
        df_out = df_out.sort_index()
    else:
        df_out = pd.DataFrame()

    return df_out


def merge_dicts(dict1, dict2, update_only=False):
    """Merge the contents of two dicts.

    Parameters
    ----------
    dict1 : dict
        Dictionary to be updated with dict2.

    dict2 : dict
        Dictionary to merge into dict1.

    update_only : bool
        Only update values of key existing in dict1.

    Returns
    -------
    dict
        Merged dictionary.

    Example
    -------
    Run the function with updating and appending:

    >>> from remix.framework.tools.utilities import merge_dicts
    >>> dict1 = {"a": {"b": 2}, "c": 1}
    >>> dict2 = {"a": {"b": 3, "c": 5}, "d": {"e": 0}}
    >>> result = merge_dicts(dict1, dict2)
    >>> result["a"]["b"]
    3
    >>> result["a"]["c"]
    5
    >>> result["d"]
    {'e': 0}

    Allowing updating only will throw an error:

    >>> result = merge_dicts(dict1, dict2, update_only=True)
    Traceback (most recent call last):
      ...
    AttributeError: The key "c" of dict2 is not in the current level keys of dict1. If you call this method with update_only=True you cannot add new keys to dict1. Available keys of dict1 at this level are "b".
    """
    result = deepcopy(dict1)

    for key, value in dict2.items():
        if update_only and (key not in result):
            msg = (
                f'The key "{key}" of dict2 is not in the current level keys of dict1. If you call this method '
                "with update_only=True you cannot add new keys to dict1. Available keys of dict1 at this level "
                'are "' + '", "'.join(result.keys()) + '".'
            )
            raise AttributeError(msg)
        if isinstance(value, Mapping):
            result[key] = merge_dicts(
                result.get(key, {}), value, update_only=update_only
            )
        else:
            result[key] = deepcopy(dict2[key])

    return result


def concat_ts(df_list):
    """Concatenate profiles from list of pandas.DataFrames.

    Parameters
    ----------
    df_list : list
        List of pandas.DataFrames.

    Returns
    -------
    pandas.DataFrame
        Single pandas.DataFrame.
    """
    df_out = pd.DataFrame()

    if len(df_list) > 0:
        idx = pd.MultiIndex.from_tuples(np.concatenate([i.index for i in df_list]))
        col = df_list[0].columns
        data = np.concatenate([i.to_numpy() for i in df_list])
        df_out = pd.DataFrame(data=data, index=idx, columns=col).dropna().astype(float)

    return df_out


def read_dat(file: str):
    """Read :code:`.dat` files into pandas.DataFrames.

    Parameters
    ----------
    file : str
        Name of the :code:`.dat` file.

    Returns
    -------
    pandas.DataFrame : pandas.DataFrame
        Same content as the input code:`.dat` file.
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
        if type(df.index) != pd.MultiIndex:
            df.index = df.index.astype(str)

    if isinstance(df.index, pd.MultiIndex):
        drop_index_levels = list(range(1, len(df.index.levels), 2))
        df.index = df.index.droplevel(drop_index_levels)
        if isinstance(df.index, pd.MultiIndex):
            df.index.names = [None] * len(df.index.levels)

            for i in range(len(df.index.levels)):
                idx = df.index.levels[i].astype(str)
                df.index = df.index.set_levels(idx, level=i)



    elif len(df.index) == 0 and len(df.columns) == 3:
        # special case of a map with one item
        df = pd.read_csv(file, sep=r"\s+", skiprows=skiplines, header=None)
        df = df.set_index([0, 2])
        df.index.names = [None, None]
        df = pd.DataFrame(index=df.index)

    if (len(df.index) == 0) and (len(df.columns) == 1):
        # special case of a list with one item
        df = pd.read_csv(file, header=None)
        df[0] = df[0].astype(str)
        df = df.set_index(0)

    if (len(df.index) == 0) and (len(df.columns) == 2):
        # special case of a list with one item and comments
        df = pd.read_csv(file, header=None)
        df[0] = df[0].astype(str).str.split("\"")
        df[0] =  df[0][0][0].strip()
        df = df.set_index(0)

    return df


def to_dat(df: pd.DataFrame, fname: str):
    """Transform pandas.DataFrames to :code:`.dat` files.

    Parameters
    ----------
    df : pandas.DataFrame
        pandas.DataFrame.
    fname : str
        File name; path to file the pandas.DataFrame is supposed to be written to.
    """
    Path(fname).parent.mkdir(parents=True, exist_ok=True)
    df_out = df.copy()

    if isinstance(df_out.index, pd.MultiIndex):
        idx_gms = pd.Index(
            [" . ".join(map(str, df_out.iloc[i].name)) for i in range(len(df_out))]
        )
        df_out.set_index(idx_gms, inplace=True)

    contents = ""
    if not df.empty:
        contents = df_out.to_string(index_names=False, sparsify=False)
    else:
        if len(df.index) > 0 and len(df.columns) == 0:
            setlist = df.index.tolist()
        elif len(df.index) == 0 and len(df.columns) > 0:
            setlist = df.columns.tolist()
        else:
            return

        if isinstance(setlist[0], tuple):
            setlist = [" . ".join(i) for i in setlist]
        for element in setlist:
            contents += str(element) + "\n"

    with open(fname, "w") as outData:
        outData.write(contents)


# monkey patching intended here?
pd.DataFrame.to_dat = to_dat


def get_limited_df(df: pd.DataFrame, file: str, _logger: FunctionType = lambda x: None):
    """Limit a DataFrame to 80,000 lines.

    Parameters
    ----------
    df : pandas.DataFrame
        Original DataFrame from raw input data.
    file : str
        Path of the input file
    _logger : FunctionType, optional
        A logging function that takes strings as input, by default lambda x: None.

    Returns
    -------
    pandas.DataFrame
        Rounded data conform with the 80,000 lines limit of GAMS.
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
                _logger(
                    "Maximum line length {} for file {} - continuing".format(lmax, file)
                )
            return df_new
        else:
            if _logger is not None:
                _logger(
                    "Maximum line length {} for file {} - automatic rounding to fewer digits".format(
                        lmax, file
                    )
                )
    return df_new


def read_remix_csv(file, schema=None):
    """Read input data with no column names in the csv inputs.

        This function expects that the index columns are empty.

    Parameters
    ----------
    file : str
        Path to the file.

    Returns
    -------
    pandas.DataFrame
        pandas.DataFrame with the data stored from the .csv file.
    """
    if os.stat(file).st_size == 0:
        return None
    df = pd.read_csv(file)
    if len(df.columns) == 1:
        df = pd.read_csv(file, header=None)
        df[0] = df[0].astype(str)
        df = df.set_index(0)
        if all(" . " in s for s in list(df.index)):
            # this seems to be a map
            df.index = pd.MultiIndex.from_tuples(
                [tuple(s.split(" . ")) for s in df.index]
            )

    else:
        if schema is None:
            index_cols = [col for col in df.columns if "Unnamed" in col]
            index_length = len(index_cols)
            # Turn the indeces into strings (?) performance penalty?
            df = df.set_index(index_cols)
            df.index.names = [None] * index_length

        elif isinstance(schema, dict):
            index_columns = [fk["fields"][0] for fk in schema["foreignKeys"]]
            try:
                df = df.set_index(index_columns)
            except KeyError:
                index_columns = [ix for ix in index_columns if ix.lower() not in ["timemodel"]]
                df = df.set_index(index_columns)

        else:
            msg = "The provided schema must be a dictionary."
            raise TypeError(msg)


        for i in range(len(df.index.levels)):
            idx = df.index.levels[i].astype(str)
            df.index = df.index.set_levels(idx, level=i)
    return df


def read_file(file):
    """Read input data for a DataFrame from a .csv or .dat file.

    Parameters
    ----------
    file : str
        Path to the file.

    Returns
    -------
    pandas.DataFrame
        pandas.DataFrame with the data stored from the file.
    """
    if file.endswith(".csv"):
        df = read_remix_csv(file)
    elif file.endswith(".dat"):
        df = read_dat(file)
    else:
        raise TypeError("File extension not valid")
    return df


def build_timeseries_range(as_list: bool = False):
    """Build a list for the time steps of the REMix model.

    Parameters
    ----------
    as_list : bool
        Get the time series as list, by default False.

    Returns
    -------
    list
        Timesteps from 1 through 8760.
    """
    return (
        [[f"t{str(n).zfill(4)}"] for n in range(1, 8761)]
        if as_list
        else [f"t{str(n).zfill(4)}" for n in range(1, 8761)]
    )


def read_remix_gdx_all(gdx_path: str):
    """Read in :code:`.gdx` file into dictionary of pandas.DataFrames with GAMS Transfer.

    Parameters
    ----------
    gdx_path : str
        path to :code:`.gdx` file.

    Returns
    -------
    dict
        Dictionary of pandas.DataFrames in shape to run with REMix evaluation scripts.
    """
    # GAMS is using old code, keep this warning until they update their API
    # This is the warning:
    # FutureWarning: In a future version, `df.iloc[:, i] = newvals` will attempt to set the values inplace instead of
    # always setting a new array. To retain the old behavior, use either `df[df.columns[i]] = newvals` or, if columns
    # are non-unique, `df.isetitem(i, newvals)` self._records.iloc[:, n] = self._records.iloc[:, n].astype( ...
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        gt_container = gt.Container(gdx_path)
        results = {}

        for gdx_symbol in gt_container.data.keys():
            if gt_container.data[gdx_symbol].records is not None:
                df = read_remix_gdx_symbol(gt_container, gdx_symbol)
                results[gdx_symbol] = df

    return results


def read_remix_gdx_symbol(gt_container: gt.Container, gdx_symbol: str):
    """Read in gdx files into pandas.DataFrames with GAMS Transfer.

    Parameters
    ----------
    gt_container : GamsTransfer.Container
        The GamsTransfer.Container object holding the result data.
    gdx_symbol : str
        String of gdx_symbol in REMix model output, e.g. "converter_caps", "commodity_balance", ...

    Returns
    -------
    pandas.DataFrame
        DataFrame with the result data from the gdx_symbol.
    """
    df = gt_container.data[gdx_symbol].records.copy()
    df = df.rename(
        columns={col: "_".join(col.split("_")[:-1]) for col in df.columns if "_" in col}
    )
    df = df.set_index(df.columns.to_list()[:-1])
    return df


def fill_missing_values_in_timeseries(df, timemodel):
    """
    Fill missing values (0.0) in timeseries.

    GAMS truncates the result data where a value is equal to 0. In time series plotting, this is disadvantagous,
    because depending on the commodity time series have different lenght.

    Parameters
    ----------
    df : pandas.DataFrame
        Pandas DataFrame containing time series result data, e.g. commodity_balance, or transport_line_flows.
    timemodel : pandas.DataFrame
        Pandas DataFrame with either the timeModel or preferrably the timeModelToCalc.

    Returns
    -------
    pandas.DataFrame
        The timeseries with missing values added as 0.0.

    Raises
    ------
    ValueError
        If the provided input dataframe does not have a time dimension.
    """
    if "timeModel" not in df.index.names:
        msg = "The data provided does not have a timeModel dimension."
        raise ValueError(msg)

    lvl_pre = list(range(len(df.index.names))[:df.index.names.index("timeModel")])
    lvl_time = [df.index.names.index("timeModel")]
    lvl_post = list(range(len(df.index.names))[df.index.names.index("timeModel"):][1:])
    lvl_reorder = lvl_time + lvl_pre + lvl_post

    mi = pd.MultiIndex.from_product(
        [timemodel.index, df.index.droplevel(lvl_time).unique().to_list()]
    )
    mi_time = mi.get_level_values(0)
    mi_sub = pd.MultiIndex.from_tuples(mi.get_level_values(1))

    idx_new = pd.MultiIndex.from_arrays(
        [mi_time] + [mi_sub.get_level_values(i) for i in range(len(mi_sub.levels))]
    )
    idx_new = idx_new.reorder_levels(lvl_reorder)
    idx_new.names = df.index.names
    df = df.reindex(idx_new).fillna(0).sort_index()

    return df


def is_empty(value: Union[pd.DataFrame, list]):
    """Empty list OR DataFrame.

    Parameters
    ----------
    value: pandas.DataFrame, list
        List or pandas.DataFrame.

    Returns
    -------
    bool
        True if the list or pandas.DataFrame is empty.
    """
    if isinstance(value, pd.DataFrame):
        if value.empty and isinstance(value.index, pd.MultiIndex):
            return all(len(i) == 0 for i in value.index.values)
        return value.empty
    if isinstance(value, list):
        return len(value) == 0

def is_timeseries(name: str) -> bool:
    """Check if the name corresponds to a time series.

    Parameters
    ----------
    name : str
        Name of the parameter to be checked.

    Returns
    -------
    bool
        True if the name corresponds to a time series.
    """
    return any(identifier in name.lower() for identifier in PROFILEIDS)


def is_map(name: str) -> bool:
    """Check if the name corresponds to a map.

    Parameters
    ----------
    name : str
        Name of the parameter to be checked.

    Returns
    -------
    bool
        True if the name corresponds to a map.
    """
    return "map_" in name.lower()