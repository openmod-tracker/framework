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


def gdxtojson(gdxf, jsonf, gamsDir, skipts=False):
    syms = {}
    gdxH = gdx.new_gdxHandle_tp()

    if not os.path.exists(gamsDir):
        raise IOError('GAMS directory not found at: '+gamsDir)

    if not os.path.exists(gdxf):
        raise IOError('Input file not found at: '+gdxf)

    # initialize GAMS workspace
    err, _ = gdx.gdxCreateD(gdxH, gamsDir, gdx.GMS_SSSIZE)
    if err != 1: raise GDXError('Could not initialize GDX workspace - call: gdxCreateD')
    err, _ = gdx.gdxOpenRead(gdxH, gdxf)
    if err != 1: raise GDXError('Could not open GDX file - call: gdxOpenRead File='+str(gdxf))
    err, symCnt, elemCnt = gdx.gdxSystemInfo(gdxH)
    if err != 1: raise GDXError('Could not retrieve GDX Info - call: gdxSystemInfo')
    
    # load symbol names
    symdict = {}
    
    for isnr in range(symCnt+1):
        err, name, dim, dtype = gdx.gdxSymbolInfo(gdxH, isnr)
        if err != 1: raise GDXError('Could not retrieve Symbol info - call: gdxSymbolInfo SymbolIdent='+str(isnr))
        err, recCnt, _, cmt = gdx.gdxSymbolInfoX(gdxH, isnr)
        if err != 1: raise GDXError('Could not retrieve Symbol info - call: gdxSymbolInfoX SymbolIdent='+str(isnr))
        
        if isnr == 0:
            continue
        else:
            symdict[name] = {}
        
            err, _ = gdx.gdxDataReadRawStart(gdxH, isnr)
            if err != 1: raise GDXError('Could not initialize data read - call: gdxDataReadRawStart SymbolIdent='+str(name))
            
            for iRecId in range(recCnt):
                err, labels, data, _ = gdx.gdxDataReadRaw(gdxH)
                if err != 1: raise GDXError('Could not read record - call: gdxDataReadRaw SymbolIdent='+str(name))
                str_labels = [gdx.gdxUMUelGet(gdxH, idx)[1] for idx in labels]
                
                if skipts:
                    r = re.compile("^t[0-9]{4}")
                    if len(list(filter(r.match, str_labels))) > 0:
                        continue
                
                symdict[name][".".join(str_labels)] = data[0]
    
    with open(jsonf, "w") as outfile:
        json.dump(symdict, outfile, indent=2)