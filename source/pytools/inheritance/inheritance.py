import glob, os
import pandas as pd
import numpy as np
from pathlib import Path
import math
import hashlib
import time
from io import StringIO


def get_limited_df(df, file, _logger=None):
    """Used to avoid errors related to file width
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


def read_dat(file):
    if os.stat(file).st_size == 0:
        return None
    skiplines = []
    comments = False
    with open(file) as f:
        for ln, line in enumerate(f):
            if line.startswith("*"):
                skiplines.append(ln)
            if '"' in line:
                comments = True
    if comments:
        df = pd.read_csv(file, sep=r".", skiprows=skiplines)
    else:
        df = pd.read_csv(file, sep=r"\s+", skiprows=skiplines)

    if isinstance(df.index, pd.RangeIndex):
        if comments:
            df = pd.read_csv(file, sep=r".", skiprows=skiplines, header=None)
        else:
            df = pd.read_csv(file, sep=r"\s+", skiprows=skiplines, header=None)
        df = df.set_index(list(df.columns))
        df.index.names = ["" for i in df.index.names]

    if isinstance(df.index, pd.MultiIndex):
        drop_index_levels = list(range(1, len(df.index.levels), 2))
        df.index = df.index.droplevel(drop_index_levels)
        for i in range(len(df.index.levels)):
            idx = df.index.levels[i].astype(str)
            df.index.set_levels(idx, level=i)
    return df

def read_csv(file):
    """This function expects that the index columns are empty."""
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
    if file.endswith(".csv"):
        df = read_csv(file)
    elif file.endswith(".dat"):
        df = read_dat(file)
    else:
        assert 1 == 0, "File extension not valid"
    return df

def merge_dfs(df_list):
    if len(df_list) > 0:
        df_out = pd.concat(df_list, axis=0)
        df_out = df_out.groupby(level=[i for i in range(df_out.index.nlevels)]).agg("last")
        df_out = df_out.fillna(0).sort_index()
    else:
        df_out = pd.DataFrame()
    return df_out

def get_paths_per_file(base_path, scen_dir, fileformat, _logger):
    """Get all the paths associated with a file extension"""
    scen_list = ["/".join(Path(scen_dir).parts[:i]) for i, p in enumerate([""] + list(Path(scen_dir).parts))]
    dat_list = [glob.glob(base_path + "/" + scen_part + "/*.dat") for scen_part in scen_list]
    csv_list = [glob.glob(base_path + "/" + scen_part + "/*.csv") for scen_part in scen_list]
    len_dat = len([dat for dat_scen in dat_list for dat in dat_scen])
    len_csv = len([csv for csv_scen in csv_list for csv in csv_scen])
    if fileformat=="dat":
        if len_dat == 0:
            if _logger is not None:
                _logger("No .dat files found, loading .csv files")
            file_list = csv_list
        else:
            if _logger is not None:
                _logger("Loading .dat files")
            file_list = dat_list
    elif fileformat=="csv":
        if len_csv == 0:
            if _logger is not None:
                _logger("No .csv files found, loading .dat files")
            file_list = dat_list
        else:
            if _logger is not None:
                _logger("Loading .csv files")
            file_list = csv_list
    else:
        if _logger is not None:
            _logger("Format not valid, attempting to find .dat files")
        file_list = dat_list if len_dat != 0 else csv_list

    file_list = [i for j in file_list for i in j]
    assert len(file_list) > 0, "No files found, aborting."
    file_list_lower = {}

    for f in file_list:
        if f.lower() not in file_list_lower.keys():
            file_list_lower[f.lower()] = []
        file_list_lower[f.lower()].append(f)

    for fl in file_list_lower.values():
        assert (len(fl) == 1), "Found duplicate files or folders, rerun REMix after fixing the ambiguity in the following paths: {}".format(fl)

    paths_per_file = {}
    for file in file_list:
        if Path(file).name.lower() not in paths_per_file.keys():
            paths_per_file[Path(file).name.lower()] = []
        paths_per_file[Path(file).name.lower()].append(file)

    return paths_per_file

def main_inheritance(scr_dir, base_path, scen_dir, roundts=0, cache=0, fileformat="dat", _logger=None):
    """Main inheritance loop"""
    paths_per_file = get_paths_per_file(base_path, scen_dir, fileformat, _logger)

    for file, path_list in paths_per_file.items():
        start_time = time.time()
        if _logger is not None:
            _logger("Inheriting data for file {}".format(file))
        load_cached_csv = None
        file_can_be_cached = False
        cache_up_to_date = False
        md5_list = []
        if len(path_list) > 1 and cache == 1:
            max_path_length = 0
            cache_path = base_path
            # Determine maximum specificity of file and obtain MD5s
            start_md5 = time.time()
            for p in path_list:
                if len(p) > max_path_length:
                    max_path_length = len(p)
                    cache_path = p[: -len(file)]
                md5_list.append(hashlib.md5(Path(p).read_bytes()).hexdigest())
            stop_md5 = time.time()
            # Are files identical?
            if len(list(set(md5_list))) == 1:
                path_list = [path_list[0]]
                if _logger is not None:
                    _logger("No data merging needed. All files named {} are identical".format(file))
            else:
                file_can_be_cached = True
                cached_file = cache_path + "/" + file.replace(".dat", ".cache").replace(".csv", ".cache")
                md5_file = cached_file + "_md5"
                if Path(md5_file).is_file() and Path(cached_file).is_file():
                    md5_cache_file = open(md5_file, "r")
                    cached_md5_list = [entry.replace("\n", "") for entry in md5_cache_file.readlines()]
                    md5_cache_file.close()
                    # identical to current files?
                    if len(cached_md5_list) == len(md5_list):
                        cache_up_to_date = True
                        for cached in cached_md5_list:
                            cache_up_to_date = (cached in md5_list) and cache_up_to_date
                        if cache_up_to_date:
                            if _logger is not None:
                                _logger("Valid cache found for {}!".format(file))
                            load_cached_csv = cached_file
                        else:
                            if _logger is not None:
                                _logger("Outdated cache found for {}. Skipping...".format(file))

        if not cache_up_to_date:
            if not (file.startswith("set_")):
                df_list = [read_file(path) for path in path_list]
                df_list = [df for df in df_list if df is not None]
                df = merge_dfs(df_list)
            else:
                if len(path_list) > 1:
                    if _logger is not None:
                        _logger("{} was inherited from {}".format(file, path_list[-1]))
                df = read_file(path_list[-1])
            if df is not None:
                if len(df.index) == 0 and len(df.columns) == 0:
                    continue

                elif len(df.index) > 0 and len(df.columns) == 0:
                    setlist = df.index.tolist()
                    if isinstance(setlist[0], tuple):
                        setlist = [" . ".join(i) for i in setlist]
                    with open(scr_dir + "/" + file.replace(".dat", ".csv"), "w") as outData:
                        for element in setlist:
                            outData.write(str(element) + "\n")

                elif len(df.index) == 0:  # Special case for sets with only 1 entry
                    setlist = df.columns.tolist()
                    if isinstance(setlist[0], tuple):
                        setlist = [" . ".join(i) for i in setlist]
                    with open(scr_dir + "/" + file.replace(".dat", ".csv"), "w") as outData:
                        for element in setlist:
                            outData.write(str(element) + "\n")

                else:
                    if len(df.columns) > 1000 and roundts == 1:
                        df = get_limited_df(df, file, _logger=_logger)
                    src_file = scr_dir + "/" + file.replace(".dat", ".csv")
                    df.to_csv(src_file)
                    if file_can_be_cached:  # write new cache
                        stop_time = time.time()
                        with open(md5_file, "w") as outData:
                            for element in md5_list:
                                outData.write(str(element) + "\n")
                        df.to_csv(cached_file)
                        with open(cached_file + "_time", "w") as outData:
                            outData.write("{:1.3f}".format(stop_time - start_time) + "\n")
                            outData.write("{:1.3f}".format(stop_md5 - start_md5) + "\n")

        else:
            if _logger is not None:
                _logger("Inherited {} gathered from cache".format(file))
            origin = open(load_cached_csv, "r")
            copy = open(scr_dir + "/" + file.replace(".dat", ".csv"), "wt")
            line = origin.read()
            copy.write(str(line))
            origin.close()
            copy.close()
            stop_time = time.time()
            if Path(load_cached_csv + "_time").is_file():
                profiling_file = open(load_cached_csv + "_time", "r")
                data = profiling_file.readlines()
                if _logger is not None:
                    _logger(
                        "{:1.3f}s elapsed. Non-cached inheritance took {}s of which {}s were needed for checksumming.".format(
                            stop_time - start_time,
                            data[0].replace("\n", ""),
                            data[1].replace("\n", ""),
                        )
                    )
