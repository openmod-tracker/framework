import yaml
import fiona
import pyproj
import numpy as np
import pandas as pd
from pathlib import Path
from shapely.validation import make_valid
from shapely.geometry import Polygon, MultiPolygon, LineString, shape
from shapely.ops import transform
import matplotlib
from matplotlib import pyplot as plt
from matplotlib.patches import Polygon as PolyPatch
from matplotlib.collections import PatchCollection, LineCollection
from remix.framework.tools.gdx import GDXEval
import cartopy.crs as ccrs
import cartopy.feature as cfeature


idx = pd.IndexSlice

def make_geo_valid(ob):
    return ob if ob.is_valid else make_valid(ob.geoms)


def load_polypatches(shp, shp_attr):
    coll = {}
    with fiona.open(shp, "r") as f:
        crs_source = pyproj.CRS(f.crs)
        crs_target = pyproj.CRS('EPSG:3857')
        project = pyproj.Transformer.from_crs(crs_source, crs_target, always_xy=True).transform
        for i in f:
            geo = shape(i["geometry"])
            geo_t = transform(project, geo)
            coll[i["properties"][shp_attr]] = geo_t

    patch_coll = {}
    for k, i in coll.items():
        if isinstance(i, MultiPolygon):
            patch_coll[k] = [PolyPatch(xy=np.array(j.exterior.coords.xy).T, closed=True) for j in i.geoms]
        elif isinstance(i, Polygon):
            patch_coll[k] = [PolyPatch(xy=np.array(i.exterior.coords.xy).T, closed=True)]
        elif isinstance(i, LineString):
            patch_coll[k] = [np.array(i.coords.xy).T]
            if "__" in k:
                k_r = "__".join(reversed(k.split("__")))
                patch_coll[k_r] = [np.fliplr(np.array(i.coords.xy)).T]

    return patch_coll


def get_cmap(cmap, data, limits):
    cmap = matplotlib.cm.get_cmap(cmap)
    if limits is None:
        limits = [None, None]
    if limits[0] is None:
        limits[0] = float(data.min())
    if limits[1] is None:
        limits[1] = float(data.max())
    return cmap, limits


def plot_lines(ax, data, patch_coll, cmap, limits):
    for ikey in data.index.values:
        if ikey in patch_coll:
            ax.add_collection(
                LineCollection(
                    patch_coll[ikey],
                    edgecolor=cmap(float((data.loc[ikey] - limits[0]) / (limits[1] - limits[0]))),
                    linewidths=8 * float((data.loc[ikey] - limits[0]) / (limits[1] - limits[0])),
                    zorder=2,
                )
            )
        else:
            print(f"Dataframe index {ikey} has no corresponding shape")

    return ax


def plot_patches(ax, data, patch_coll, cmap, limits):
    for ikey in data.index.values:
        if ikey in patch_coll:
            ax.add_collection(
                PatchCollection(
                    patch_coll[ikey],
                    facecolor=cmap(float((data.loc[ikey] - limits[0]) / (limits[1] - limits[0]))),
                    edgecolor="k",
                    linewidths=0.3,
                    zorder=2,
                )
            )
        else:
            print(f"Dataframe index {ikey} has no corresponding shape")

    return ax


def plot_background(ax, data, patch_coll):
    for ikey in data.index.values:
        if ikey in patch_coll:
            ax.add_collection(
                PatchCollection(
                    patch_coll[ikey],
                    facecolor="#fcfcfc",
                    edgecolor="k",
                    linewidths=0.3,
                    zorder=2,
                )
            )
        else:
            print(f"Dataframe index {ikey} has no corresponding shape")

def plot_choropleth(
    data, shp, shp_attr, ax=None, background=True, lat=None, lon=None, limits=None, cmap="viridis", cbar=True, clabel=None, patch_coll=None
):  
    fig =None
    if patch_coll is None:
        patch_coll = load_polypatches(shp, shp_attr)

    idx_match = [i for i in set(data.index.get_level_values(0)) if i in list(patch_coll.keys())]
    data = data.loc[idx[idx_match]]

    if ax is None:
        fig = plt.figure(figsize=[6, 8])
        ax = fig.add_axes([0.02, 0.02, 0.96, 0.96], projection=ccrs.epsg(3857))

    if background:
        ax.add_feature(cfeature.NaturalEarthFeature('physical', 'land', '10m', edgecolor='face', facecolor="#e0e0e0"))
        # ax.add_feature(cfeature.NaturalEarthFeature('physical', 'lakes', '10m', edgecolor='face', facecolor="#ffffff"))

    cmap, limits = get_cmap(cmap, data, limits)

    ax = plot_patches(ax, data, patch_coll, cmap, limits)

    if cbar:
        cax1 = ax.inset_axes([1.03, 0.0, 0.07, 1.0])
        norm = matplotlib.colors.Normalize(vmin=limits[0], vmax=limits[1])
        scamap = matplotlib.cm.ScalarMappable(norm=norm, cmap=cmap)
        cbar = plt.colorbar(scamap, cax=cax1, orientation="vertical", label=clabel)

    ax.set_extent([*lon, *lat])
    return fig, ax


def plot_network(
    data,
    shp,
    shp_attr,
    ax=None,
    background=True,
    backgr_shp=None,
    backgr_attr=None,
    lat=None,
    lon=None,
    limits=None,
    cmap="viridis",
    cbar=True,
    clabel=None,
    patch_coll=None,
):
    fig = None
    # Take abs for undirected flow volumes
    data = data.abs()

    if patch_coll is None:
        patch_coll = load_polypatches(shp, shp_attr)

    if backgr_shp is not None and backgr_attr is not None:
        backgr_coll = load_polypatches(backgr_shp, backgr_attr)

    idx_match = [i for i in set(data.index.get_level_values(0)) if i in list(patch_coll.keys())]
    data = data.loc[idx[idx_match]]

    if ax is None:
        fig = plt.figure(figsize=[6, 8])
        ax = fig.add_axes([0.02, 0.02, 0.96, 0.96], projection=ccrs.epsg(3857))

    if background:
        ax.add_feature(cfeature.NaturalEarthFeature('physical', 'land', '10m', edgecolor='face', facecolor="#e0e0e0"))
        # ax.add_feature(cfeature.NaturalEarthFeature('physical', 'lakes', '10m', edgecolor='face', facecolor="#ffffff"))

    cmap, limits = get_cmap(cmap, data, limits)

    if backgr_shp is not None and backgr_attr is not None:
        plot_background(ax, data, backgr_coll)

    ax = plot_lines(ax, data, patch_coll, cmap, limits)

    if cbar:
        cax1 = ax.inset_axes([1.03, 0.0, 0.07, 1.0])
        norm = matplotlib.colors.Normalize(vmin=limits[0], vmax=limits[1])
        scamap = matplotlib.cm.ScalarMappable(norm=norm, cmap=cmap)
        cbar = plt.colorbar(scamap, cax=cax1, orientation="vertical", label=clabel)

    ax.set_extent([*lon, *lat])
    return fig, ax


def filter_dataframe(df, filter):
    for idx, sel in filter.items():
        if idx in df.index.names:
            _indexer = [slice(None)] * len(df.index.levels)
            idx_pos = df.index.names.index(idx)
            _indexer[idx_pos] = sel
            indexer = tuple(_indexer)
            df = df.loc[indexer, slice(None)]
    return df


def generate_choropleths(cfg_choro, gdxeval=None):
    assert "gdx" in cfg_choro and "shp" in cfg_choro and "shp_attr" in cfg_choro
    gdx = cfg_choro["gdx"]
    shp = cfg_choro["shp"]
    shp_attr = cfg_choro["shp_attr"]
    patch_coll = load_polypatches(shp, shp_attr)

    if gdxeval is None:
        res_gdx = GDXEval(gdx)
    else:
        res_gdx=gdxeval

    lat = cfg_choro["lat"] if "lat" in cfg_choro else None
    lon = cfg_choro["lon"] if "lon" in cfg_choro else None

    if "plots" in cfg_choro and cfg_choro["plots"] is not None:
        for k, cfg_plot in cfg_choro["plots"].items():
            assert "symbol" in cfg_plot
            scale = cfg_plot["scale"] if "scale" in cfg_plot else 1
            label = cfg_plot["label"] if "label" in cfg_plot else None

            data = res_gdx[cfg_plot["symbol"]] * float(scale)

            if "filter" in cfg_plot:
                data = filter_dataframe(data, cfg_plot["filter"])

            if "accNodesModel" in data.index.names:
                spatial = "accNodesModel"
            elif "nodesModel" in data.index.names:
                spatial = "nodesModel"

            if "accYears" in data.index.names:
                years = "accYears"
            elif "years" in data.index.names:
                years = "years"

            for y in set(data.index.get_level_values(years)):
                data_plt = filter_dataframe(data, {years: y})
                data_plt = data_plt.groupby(spatial).sum()

                # print(f"Creating choropleth plot {k} for year {y}")
                fig, ax = plot_choropleth(data_plt, shp, shp_attr, lat=lat, lon=lon, clabel=label, patch_coll=patch_coll)
                plot_dir = Path("plots", "choropleth")
                plot_dir.mkdir(exist_ok=True, parents=True)
                plt.savefig(f"{plot_dir}/{k}_{y}.png", bbox_inches="tight", dpi=300)
                plt.savefig(f"{plot_dir}/{k}_{y}.svg", bbox_inches="tight")
                print(f"Saved choropleth plot {plot_dir}/{k}_{y}.png")



def generate_networks(cfg_netw, gdxeval=None):
    assert "gdx" in cfg_netw and "shp" in cfg_netw and "shp_attr" in cfg_netw
    gdx = cfg_netw["gdx"]
    shp = cfg_netw["shp"]
    shp_attr = cfg_netw["shp_attr"]
    patch_coll = load_polypatches(shp, shp_attr)

    if gdxeval is None:
        res_gdx = GDXEval(gdx)
    else:
        res_gdx=gdxeval

    lat = cfg_netw["lat"] if "lat" in cfg_netw else None
    lon = cfg_netw["lon"] if "lon" in cfg_netw else None

    if "plots" in cfg_netw:
        for k, cfg_plot in cfg_netw["plots"].items():
            assert "symbol" in cfg_plot
            scale = cfg_plot["scale"] if "scale" in cfg_plot else 1
            label = cfg_plot["label"] if "label" in cfg_plot else None

            data = res_gdx[cfg_plot["symbol"]] * float(scale)
            data["link"] = data.index.get_level_values(0).astype(str) + "__" + data.index.get_level_values(1).astype(str)
            data = data.droplevel(["nodesModel_start", "nodesModel_end", "linksModel"])
            data = data.set_index("link", append=True)

            if "filter" in cfg_plot:
                data = filter_dataframe(data, cfg_plot["filter"])

            if "accYears" in data.index.names:
                years = "accYears"
            elif "years" in data.index.names:
                years = "years"

            for y in set(data.index.get_level_values(years)):
                data_plt = filter_dataframe(data, {years: y})
                data_plt = data_plt.groupby("link").sum()

                # print(f"Creating network plot {k} for year {y}")
                fig, ax = plot_network(data_plt, shp, shp_attr, lat=lat, lon=lon, patch_coll=patch_coll)#, backgr_shp=backgr_shp, backgr_attr=backgr_attr)
                plot_dir = Path("plots", "network")
                plot_dir.mkdir(exist_ok=True, parents=True)
                plt.savefig("test.png", bbox_inches="tight", dpi=300)
                plt.savefig(f"{plot_dir}/{k}_{y}.png", bbox_inches="tight", dpi=300)
                plt.savefig(f"{plot_dir}/{k}_{y}.svg", bbox_inches="tight")
                print(f"Saved network plot {plot_dir}/{k}_{y}.png")


def run_plotting(yml):
    with open(yml, "r") as yf:
        cfg = yaml.load(yf, Loader=yaml.FullLoader)

    if "choropleth" in cfg:
        generate_choropleths(cfg["choropleth"])

    if "network" in cfg:
        generate_networks(cfg["network"])
