
* pandas based data inheritance reading in the dat files, merging them and writing csv files in the scrdir

$onVerbatim
$iftheni.doInheritance not "%system.FE%"==".dmp"

$if not set doformatting  $setglobal doformatting   0
$offVerbatim

$onEmbeddedCode  Python:
    import glob, os
    import pandas as pd
    import numpy as np
    from pathlib import Path
    import math
    from io import StringIO

    def get_digits_limiter(df, file):
        for digits in [None, 4, 3, 2, 1, 0]:
            textbuf = StringIO()

            if digits is None:
                df.to_csv(textbuf)
            else:
                df.round(digits).to_csv(textbuf)

            text = textbuf.getvalue()
            lmax = max([len(l) for l in text.splitlines()])

            if lmax < 80e3:
                gams.printLog("Maximum line length {} for file {} - continuing".format(lmax, file))
                return digits
            else:
                gams.printLog("Maximum line length {} for file {} - automatic rounding to less digits".format(lmax, file))
        return digits

    def read_dat(file):
        if os.stat(file).st_size == 0:
            return None
        
        skiplines = []
        with open(file) as f:
            for ln, line in enumerate(f):
                if line.startswith("*"):
                    skiplines.append(ln)
        
        df = pd.read_csv(file, sep=r"\s+", skiprows=skiplines)
        
        if isinstance(df.index, pd.RangeIndex):
            df = pd.read_csv(file, sep=r"\s+", skiprows=skiplines, header=None)
            df = df.set_index(list(df.columns))
            df.index.names = ["" for i in df.index.names]
        
        if isinstance(df.index, pd.MultiIndex):
            drop_index_levels = (list(range(1, len(df.index.levels), 2)))
            df.index = df.index.droplevel(drop_index_levels)

            for i in range(len(df.index.levels)):
                idx = df.index.levels[i].astype(str)
                df.index.set_levels(idx, level=i, inplace=True)
        
        return df
    
    def merge_dfs(df_list):
        df_out = pd.DataFrame()
        if len(df_list) > 0:
            for idf in df_list:
                df_out = df_out.reindex(index=df_out.index.union(idf.index),columns=df_out.columns.union(idf.columns))
                df_out.update(idf)
            df_out = df_out.reindex(pd.MultiIndex.from_tuples(df_out.index))
            df_out = df_out.fillna(0).sort_index()
        return df_out
        
    scr_dir = Path(r'%gams.scrDir% '.strip()).as_posix()
    base_path = Path(r'%datadir% '.strip()).as_posix()
    scen_dir = Path(r'%scendir% '.strip()).as_posix()
                
    scen_list = [ "/".join(Path(scen_dir).parts[:i]) for i, p in enumerate([''] + list(Path(scen_dir).parts)) ]
    
    file_list = [ glob.glob(base_path + "/" + scen_part + "/*.dat") for scen_part in scen_list]
    file_list = [ i for j in file_list for i in j ]
    
    file_list_lower = {}
    for f in file_list:
        if f.lower() not in file_list_lower.keys():
            file_list_lower[f.lower()] = []
        file_list_lower[f.lower()].append(f)

    for fl in file_list_lower.values():
        assert(len(fl) == 1), "Found duplicate files or folders, rerun MISO after fixing the ambiguity in the following paths: {}".format(fl)

    paths_per_file = {}
    for file in file_list:
        if Path(file).name.lower() not in paths_per_file.keys():
            paths_per_file[Path(file).name.lower()] = []
        paths_per_file[Path(file).name.lower()].append(file)
    
    for file, path_list in paths_per_file.items():
        gams.printLog("Inheriting data for file {}".format(file))
        
        if not (file.startswith("set_")):
            df_list = [ read_dat(path) for path in path_list ]
            df_list = [ df for df in df_list if df is not None ]
            df = merge_dfs(df_list)
        else:
            df = read_dat(path_list[0])
        
        if df is not None:
            if len(df.index) == 0 and len(df.columns) == 0:
                continue
            
            elif len(df.index) > 0 and len(df.columns) == 0:
                setlist = df.index.tolist()
                if isinstance(setlist[0], tuple):
                    setlist = [ " . ".join(i) for i in setlist]
                with open(scr_dir + "/" + file.replace(".dat", ".csv"), 'w') as outData:
                    for element in setlist:
                        outData.write(str(element) + "\n")
                        
            elif len(df.index) == 0: # Special case for sets with only 1 entry
                setlist = df.columns.tolist()
                if isinstance(setlist[0], tuple):
                    setlist = [ " . ".join(i) for i in setlist]
                with open(scr_dir + "/" + file.replace(".dat", ".csv"), 'w') as outData:
                    for element in setlist:
                        outData.write(str(element) + "\n")
            
            else:
                if len(df.columns) > 1000 and %doformatting% == 1:
                    digits = get_digits_limiter(df, file)

                    if digits is None:
                        df.to_csv(scr_dir + "/" + file.replace(".dat", ".csv"))
                    else:
                        df.round(digits).to_csv(scr_dir + "/" + file.replace(".dat", ".csv"))

                else:
                    df.to_csv(scr_dir + "/" + file.replace(".dat", ".csv"))

$offEmbeddedCode
;

$onVerbatim
$endif.doInheritance
$offVerbatim