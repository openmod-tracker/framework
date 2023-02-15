import os
import pandas as pd
from typing import Union
from multiprocessing import Pool

try:
    import gamstransfer as gt
except ModuleNotFoundError:
    gt = None
    from remix.framework.api.run import _find_gams_pythonapi

    _find_gams_pythonapi()
    import gamstransfer as gt


def read_gdx_symbol(gdx_path: Union[str, dict], gdx_symbol: str):
    """Read in gdx files into pandas.DataFrames with GAMS Transfer.

    Parameters
    ----------
    gdx_path : str
        The path to the gdx file holding the result data.
    gdx_symbol : str
        String of gdx_symbol in REMix model output, e.g. "converter_caps", "commodity_balance", ...

    Returns
    -------
    pandas.DataFrame
        DataFrame with the result data from the gdx_symbol.
    """
    cont = gt.Container()
    cont.read(gdx_path, gdx_symbol)
    df = cont.data[gdx_symbol].records

    if df is None:
        return pd.DataFrame()

    df = df.rename(columns={col: "_".join(col.split("_")[:-1]) for col in df.columns if "_" in col})
    df = df.set_index(df.columns.to_list()[:-1])
    return df


def fill_missing_values_in_timeseries(df: pd.DataFrame, timemodel: str):
    """Fill missing values (0.0) in timeseries.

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

    lvl_pre = list(range(len(df.index.names))[: df.index.names.index("timeModel")])
    lvl_time = [df.index.names.index("timeModel")]
    lvl_post = list(range(len(df.index.names))[df.index.names.index("timeModel") :][1:])
    lvl_reorder = lvl_time + lvl_pre + lvl_post

    mi = pd.MultiIndex.from_product([timemodel.index, df.index.droplevel(lvl_time).unique().to_list()])
    mi_time = mi.get_level_values(0)
    mi_sub = pd.MultiIndex.from_tuples(mi.get_level_values(1))

    idx_new = pd.MultiIndex.from_arrays([mi_time] + [mi_sub.get_level_values(i) for i in range(len(mi_sub.levels))])
    idx_new = idx_new.reorder_levels(lvl_reorder)
    idx_new.names = df.index.names
    df = df.reindex(idx_new).fillna(0).sort_index()

    return df


class GDXEval:
    def __init__(self, gdx: Union[str, dict], fill_ts=True, lazy=True, parallel=True) -> None:
        """_summary_

        Args:
            gdx (str | dict): Path to gdx file or dictionary with gdx paths as values.
            fill_ts (bool, optional): Specify if timeseries with missing intervals should be filled in with zeros during loading. Defaults to True.
            lazy (bool, optional): Specify if loading of symbols should be done lazily. Defaults to True.
            parallel (bool, optional): Specify if multiprocessing should be used when loading from multiple gdx files. Defaults to True.
        """
        self._fill_ts = fill_ts
        self._lazy = lazy
        self._parallel = parallel
        self._gdx_dict = isinstance(gdx, dict)
        self._gdx = self.filter_scens(gdx)
        self._symbols = self.get_metadata(self._gdx)
        self._dfs = {}
        if not self._lazy:
            c = gt.Container()
            c.read(gdx)
            for k, p in c.data.items():
                self._dfs[k] = p.records

    def __repr__(self) -> str:
        """Prints the list of available symbols.

        Returns:
            str: List of available symbols.
        """
        return "Available symbols:\n" + "\n".join([f"{m}" for m in sorted(self._symbols)])

    def __getitem__(self, key: str) -> pd.DataFrame:
        """Returns the cached Dataframe or loads it from the gdx file in case of lazy loading.

        Args:
            key (str): Symbol name from the gdx file.

        Returns:
            pd.DataFrame: Dataframe containing the results.
        """
        if key not in self._dfs.keys():
            self._dfs[key] = self.get_symbol(key)
        return self._dfs[key]

    def filter_scens(self, gdx: Union[str, dict]) -> Union[str, dict]:
        """Checks if the path to the gdx file exists or filters the gdx paths in the case of a dictionary.

        Args:
            gdx (str | dict): Path to gdx file or dictionary with gdx paths as values.

        Returns:
            str | dict: Verified path or dictionary with valid gdx paths.
        """
        if self._gdx_dict:
            drop_scens = [scen for scen, pth in gdx.items() if not os.path.isfile(pth)]
            for k in drop_scens:
                print(f"File {gdx[k]} does not exist, skipping.")
                gdx.pop(k)
        elif not os.path.isfile(gdx):
            raise IOError(f"File {gdx} does not exist, aborting.")
        return gdx

    def get_metadata(self, gdx: Union[str, dict]) -> list:
        """Open the gdx file to extract symbol list from the metadata.

        Args:
            gdx (str | dict): Path to gdx file or dictionary with gdx paths as values.

        Returns:
            list: List of available symbols in the gdx file.
        """
        c = gt.Container()
        if self._gdx_dict:
            c.read(list(gdx.values())[0], records=False)
        else:
            c.read(gdx, records=False)
        return list(c.data)

    def get_symbol(self, key: str) -> pd.DataFrame:
        """Provide the dataframe based on the symbol name. An additional index is prepended in case of a gdx dictionary.

        Args:
            key (str): Symbol name from the gdx file.

        Returns:
            pd.DataFrame: Dataframe containing the results.
        """
        if self._gdx_dict:
            # Build tuple of paths and symbols to be loaded
            arg_list = tuple((pth, key) for pth in list(self._gdx.values()))

            # Parallel read-in of partial gdx files
            if self._parallel:
                with Pool() as p:
                    df_list = p.starmap(read_gdx_symbol, arg_list)
            else:
                df_list = [read_gdx_symbol(pth, key) for pth, key in arg_list]

            # Concat dataframes with additional scenario index
            df_list = [d for d in df_list if not d.empty]
            df = pd.concat(df_list, keys=self._gdx.keys())
            idxn = list(df.index.names)
            idxn[0] = "scenario"
            df.index.names = idxn
        else:
            df = read_gdx_symbol(self._gdx, key)

        if self._fill_ts and "timeModel" in df.index.names and key not in ["timeModel", "timeModelToCalc"]:
            if "timeModelToCalc" in self._symbols:
                df = fill_missing_values_in_timeseries(df, self["timeModelToCalc"])
            elif "timeModel" in self._symbols:
                df = fill_missing_values_in_timeseries(df, self["timeModel"])

        return df
