# collection of functions to evaluate REMix results
import numpy as np
import pandas as pd
from pathlib import Path
import gamstransfer as gt
import os
from subprocess import Popen, PIPE
import matplotlib
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon

from matplotlib.collections import PatchCollection

os.environ[
    "PROJ_LIB"
] = "C:/mambaforge-data/pkgs/proj-8.2.1-h5ed7ab8_0/Library/share"  # is needed for basemap package
from mpl_toolkits.basemap import Basemap

idx = pd.IndexSlice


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
    """Function to concatenate time series from list of Pandas DataFrames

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


def plot_choropleth(
    df,
    shp_file,
    shp_attrcol,
    lat,
    lon,
    title=None,
    cmap="viridis",
    clabel=None,
    limits=None,
    ax=None,
    fig=None,
    cbar=True,
):
    if ax is None:
        fig = plt.figure(figsize=[15, 10])
        ax = fig.add_axes([0.1, 0.1, 0.8, 0.8])

    if title is not None:
        ax.set_title(title)

    m = Basemap(
        llcrnrlon=lon[0],
        urcrnrlon=lon[1],
        llcrnrlat=lat[0],
        urcrnrlat=lat[1],
        rsphere=(6378137.00, 6356752.3142),
        resolution="l",
        projection="merc",
        lat_0=40.0,
        lon_0=-20.0,
        lat_ts=20.0,
        fix_aspect=True,
    )

    m.fillcontinents(color="#e0e0e0")

    m.readshapefile(shp_file, "map_layer", drawbounds=False)

    patches = {}
    for info, shape in zip(m.map_layer_info, m.map_layer):
        if info[shp_attrcol] not in patches.keys():
            patches[info[shp_attrcol]] = []
        patches[info[shp_attrcol]].append(Polygon(np.array(shape), True))

    cmap = matplotlib.cm.get_cmap(cmap)
    if limits is None:
        limits = [None, None]
    if limits[0] is None:
        limits[0] = float(df.min())
    if limits[1] is None:
        limits[1] = float(df.max())

    for ikey in df.index.values:
        if ikey in patches.keys():
            if not df.isna().loc[ikey].any():
                ax.add_collection(
                    PatchCollection(
                        patches[ikey],
                        facecolor=cmap(
                            float((df.loc[ikey] - limits[0]) / (limits[1] - limits[0]))
                        ),
                        edgecolor="k",
                        linewidths=0.5,
                        zorder=2,
                    )
                )
        else:
            print("Dataframe index {} has no corresponding shape".format(ikey))

    if cbar:
        cbar = plt.colorbar(
            matplotlib.cm.ScalarMappable(
                norm=matplotlib.colors.Normalize(vmin=limits[0], vmax=limits[1]),
                cmap=cmap,
            ),
            ax=ax,
        )

        if clabel is not None:
            cbar.set_label(clabel, rotation=90, labelpad=10)

    return fig, ax


def plot_network(
    df,
    shp_file,
    shp_attrcol,
    lat,
    lon,
    centroids,
    title=None,
    cmap="viridis",
    clabel=None,
    limits=None,
    ax=None,
    fig=None,
    cbar=True,
):

    print(id(limits))

    if ax is None:
        fig = plt.figure(figsize=[15, 10])
        ax = fig.add_axes([0.1, 0.1, 0.8, 0.8])

    m = Basemap(
        llcrnrlon=lon[0],
        urcrnrlon=lon[1],
        llcrnrlat=lat[0],
        urcrnrlat=lat[1],
        rsphere=(6378137.00, 6356752.3142),
        resolution="l",
        projection="merc",
        lat_0=40.0,
        lon_0=-20.0,
        lat_ts=20.0,
        fix_aspect=True,
    )

    m.fillcontinents(color="#e0e0e0")

    if title is not None:
        ax.set_title(title)

    # Plot model regions
    m.readshapefile(shp_file, "map_layer", drawbounds=False)

    patches = {}
    for info, shape in zip(m.map_layer_info, m.map_layer):
        if info[shp_attrcol] not in patches.keys():
            patches[info[shp_attrcol]] = []
        patches[info[shp_attrcol]].append(Polygon(np.array(shape), True))

    for ikey in patches.keys():
        ax.add_collection(
            PatchCollection(
                patches[ikey],
                facecolor="#fcfcfc",
                edgecolor="k",
                linewidths=0.5,
                zorder=2,
            )
        )

    # Plot network
    cmap = matplotlib.cm.get_cmap(cmap)
    if limits is None:
        limits = [None, None]
    if limits[0] is None:
        limits[0] = float(df.min())
    if limits[1] is None:
        limits[1] = float(df.max())

    df = df.sort_values(by=df.columns.values[-1])
    for ipos, ilink in enumerate(df.index.values):
        if len(ilink) == 1:
            start, end = ilink.split("__")
        elif len(ilink) == 2:
            start, end = ilink
        else:
            raise ("Error obtaining the link index")

        if not df.isna().loc[ilink].any():
            if start in centroids.keys() and end in centroids.keys():
                m.drawgreatcircle(
                    *centroids[start],
                    *centroids[end],
                    linewidth=7,
                    color="k",
                    solid_capstyle="round",
                )
                m.drawgreatcircle(
                    *centroids[start],
                    *centroids[end],
                    linewidth=5,
                    color=cmap(
                        float((df.iloc[ipos] - limits[0]) / (limits[1] - limits[0]))
                    ),
                    solid_capstyle="round",
                )
            else:
                if start not in centroids.keys():
                    print("No centroid defined for model node {}".format(start))
                else:
                    print("No centroid defined for model node {}".format(end))

    # for ilink in df.index.values:
    #     start, end = ilink.split("__")
    #     if not df.isna().loc[ilink]:
    #         if start in centroids.keys() and end in centroids.keys():
    #             m.drawgreatcircle(*centroids[start], *centroids[end],linewidth=5, color=cmap(((df.loc[ilink].data-limits[0])/(limits[1]-limits[0])), solid_capstyle="round")
    #         else:
    #             if start not in centroids.keys():
    #                 print("No centroid defined for model node {}".format(start))
    #             else:
    #                 print("No centroid defined for model node {}".format(end))

    if cbar:
        cbar = plt.colorbar(
            matplotlib.cm.ScalarMappable(
                norm=matplotlib.colors.Normalize(vmin=limits[0], vmax=limits[1]),
                cmap=cmap,
            ),
            ax=ax,
        )

        if clabel is not None:
            cbar.set_label(clabel, rotation=90, labelpad=10)

    return fig, ax
