import os
import re
import json 
import gdxcc as gdx
import pandas as pd
import numpy as np
from tabulate import tabulate
from pathlib import Path, PurePosixPath
from subprocess import Popen, PIPE, STDOUT


def merge_dfs(df_list):
    if len(df_list) > 0:
        df_out = pd.concat(df_list, axis=0)
        df_out = df_out.groupby(level=[i for i in range(df_out.index.nlevels)]).agg(
            "last"
        )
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

# Overload pandas DataFrame object
pd.DataFrame.to_dat = to_dat