# %% [markdown]
# ## Part c: evaluation of results
#
# As in the first basic tutorial, we want to have a quick look at the optimization results. The first part will be an
# overview of installed capacities again, in the second part we will have a look at the influence that the battery has
# on the generation profiles.

# %%
# importing dependencies
from remix.framework.tools.utilities import read_remix_gdx_all
from remix.framework.tools.plots import plot_network, plot_choropleth
import pandas as pd
import matplotlib.pyplot as plt

result_dir = "./results"

# define often-used shortcut
idx = pd.IndexSlice
# %%
# read in the output `*.gdx` file from the optimization in GAMS
results = read_remix_gdx_all(f"{result_dir}/tutorial_202.gdx")
# %% [markdown]
# ### Evaluating converter capacities

# %%
# convert converter capacities to a Pandas DataFrame
caps = results["converter_caps"]
caps = caps[caps > 0.01].dropna()  # Remove all capacities with less than 10 MW

caps.loc[idx[:, "2050", :, "Elec", "total"], :].round(2)
# %% [markdown]
# We can now check the installed connection capacities between the different model nodes. This is done in a similar
# fashion as with the converter capacities.
# %%
transport_caps = results["transport_line_caps"]

transport_caps.loc[idx[:, :, :, "2050", :, "Elec", "total"], :].round(2)
# %% [markdown]
# To get a feeling on where we benefit from the electrical network, we can check the annual transferred energy between
# model nodes. Since the network contains information on the direction of flows, we need to also account for the
# direction. The energy flow from model region A (nodesModel) to B (nodesModel_a) is defined as positive, whereas the
# flow from B to A is accounted negative. With the "balanceType" entry we can check for the individual flows from A to
# B (positive), flows from B to A (negative), annual sum of directed flows (netto = positive + negative), annual sum of
# energy transferred (brutto = positive - negative), or line utilization (flh = brutto / line capacity).

# %%
transport_flows = results["transport_line_flows_annual"]
transport_flows = transport_flows[
    transport_flows.abs() > 0.1
].dropna()  # Remove all flows with less than 0.1 GWh

transport_flows = (
    transport_flows.loc[idx[:, :, :, :, :, "Elec", "netto"], :].div(1e3).round(2)
)  # Convert to TWh

transport_flows
# %% [markdown]
#  We identified `CH_model` as the main importing model region, so we can further check the behavior of the hourly
# electricity supply.

# %%
# visualization of commodity balance for model region CH_model
commodities = results["commodity_balance"]

elec_DE = (
    commodities.loc[idx[:, "DE_model", "2050", :, "Elec"], :]
    .groupby(["timeModel", "techs"])
    .sum()
    .unstack("techs")
)

demand_DE = elec_DE.loc[:, idx[:, "Demand"]]
demand_DE.columns = demand_DE.columns.get_level_values(1)

positive_DE = elec_DE.drop(columns=("value", "Demand"))
positive_DE = positive_DE[positive_DE > 0].fillna(0)
positive_DE.columns = positive_DE.columns.get_level_values(1)

negative_DE = elec_DE.drop(columns=("value", "Demand"))
negative_DE = negative_DE[negative_DE < 0].fillna(0)
negative_DE.columns = negative_DE.columns.get_level_values(1)
# %% [markdown]
# Finding out the week with the highest / lowest usage of HVDC
# (The result of the calculation outputs the last hour of the interval)

# %%
hours_per_interval = 168  # 168 hours per week
rolling_mean = positive_DE[["HVDC"]].sum(axis=1).rolling(hours_per_interval).mean()
last_hour_max = rolling_mean.argmax()
last_hour_min = rolling_mean.argmin()
# %%
# visualization of generation in week with highest transmission to model region CH
technology_colors = {"CCGT_CH4": "#ff5f2d",
                     "GT_CH4": "#e7864b",
                     "PV": "#ffc000",
                     "Wind_onshore": "#9dc3e6",
                     "HVDC": "#70ad47",
                     "LiIon": "#cc99ff"}
background_color = "#fffaebff"
timeslice = range(last_hour_max - hours_per_interval, last_hour_max)

fig, ax1 = plt.subplots(figsize=(10, 6))
fig.patch.set_facecolor(background_color)
ax1.set_facecolor(background_color)
positive_DE.iloc[timeslice].plot.area(stacked=True, ax=ax1, color=technology_colors)

plt.legend(loc="upper left")
plt.ylabel("Generation in GWh_el")
plt.title("Generation in week with highest transmission to model region DE")

ax2 = ax1.twinx()
demand_DE.iloc[timeslice].mul(-1).plot(kind="line", stacked=True, ax=ax2, color="black")
plt.legend(loc="upper right")
plt.ylabel("Demand in GWh_el")
ax2.set_ylim(ax1.get_ylim())

fig.subplots_adjust(bottom=0.1 * demand_DE.index.nlevels)
# %%
# map defaults and options
shp_file = "../_input/tutorial"
shp_attrcol = "ISO"

lat = [35.0, 57.0]
lon = [-6.0, 20.0]

centroids = {
    "FR": (2.34, 47.15),
    "DE": (10.18, 51.35),
    "IT": (12.80, 42.61),
    "CH": (8.17, 46.86),
}

plt.rcParams.update({"figure.autolayout": True})  # use tight_layout
plt.rcParams.update({"figure.titlesize": 20})  # size suptitle
plt.rcParams.update({"figure.dpi": 75})  # size suptitle
plt.rcParams.update({"savefig.dpi": 300})  # dpi
plt.rcParams.update({"font.size": 16})  # default font size
plt.rcParams.update({"axes.titlesize": 20})  # title size per subplot
plt.rcParams.update({"axes.labelsize": 18})  # label size colormap

figsize_dual = (13.0, 6)
figsize_single = (7.5, 6)
# %%
# visualization of renewable generation per model region
df_annual = results["commodity_balance_annual"]
df_annual = (
    df_annual.reset_index()
    .replace({"CH_model": "CH", "DE_model": "DE", "FR_model": "FR", "IT_model": "IT"})
    .set_index(df_annual.index.names)
)
df_annual = df_annual.loc[idx[["DE", "CH", "FR", "IT"], "2050", :, "Elec", "netto"]]

map_pv = df_annual.loc[idx[:, :, "PV"], idx[:]].groupby("accNodesModel").sum().div(1e3)
map_wind = (
    df_annual.loc[idx[:, :, "Wind_onshore"], idx[:]]
    .groupby("accNodesModel")
    .sum()
    .div(1e3)
)

fig = plt.figure(figsize=figsize_dual)
fig.patch.set_facecolor(background_color)
ax1 = fig.add_subplot(121)
ax1.set_facecolor("#F0F8FF")
plot_choropleth(
    map_pv,
    shp_file,
    shp_attrcol,
    lat,
    lon,
    title="Power generation from PV",
    clabel="Energy in TWh",
    cmap="Oranges",
    ax=ax1,
)
ax2 = fig.add_subplot(122)
ax2.set_facecolor("#F0F8FF")
plot_choropleth(
    map_wind,
    shp_file,
    shp_attrcol,
    lat,
    lon,
    title="Power generation from wind",
    clabel="Energy in TWh",
    cmap="Blues",
    ax=ax2,
)
# %%
# visualization of energy flows between model regions
n2n_flow = results["transport_line_flows_annual"]
n2n_flow = (
    n2n_flow.reset_index()
    .replace({"CH_model": "CH", "DE_model": "DE", "FR_model": "FR", "IT_model": "IT"})
    .set_index(n2n_flow.index.names)
)

n2n_flow = n2n_flow[n2n_flow != 0].dropna(how="all")

flow_elec = (
    n2n_flow[n2n_flow != 0]
    .loc[idx[:, :, :, :, :, "Elec", "netto"]]
    .dropna()
    .groupby(["nodesModel_start", "nodesModel_end"])
    .sum()
    .div(1e3)
    .abs()
)

flow_elec = flow_elec[flow_elec > 0.1]
flow_flh = (
    n2n_flow[n2n_flow != 0]
    .loc[idx[:, :, :, :, :, "Elec", "flh"]]
    .dropna()
    .groupby(["nodesModel_start", "nodesModel_end"])
    .sum()
    .abs()
)

flow_flh = flow_flh[flow_flh > 10]

fig = plt.figure(figsize=figsize_dual)
fig.patch.set_facecolor(background_color)
ax1 = fig.add_subplot(121)
ax1.set_facecolor("#F0F8FF")
plot_network(
    flow_elec,
    shp_file,
    shp_attrcol,
    lat,
    lon,
    centroids=centroids,
    title="Annual netto transmission",
    clabel="Energy in TWh",
    cmap="Greens",
    ax=ax1,
    cbar=True,
)

ax2 = fig.add_subplot(122)
ax2.set_facecolor("#F0F8FF")
plot_network(
    flow_flh,
    shp_file,
    shp_attrcol,
    lat,
    lon,
    centroids=centroids,
    title="Annual full load hours",
    clabel="Full load hours",
    cmap="Reds",
    ax=ax2,
    cbar=True,
    limits=[0, 8760],
)

plt.show()
# %%
# total capacity per year / annual energy per year / carbon emissions per year
gen_capacities = results["converter_caps"]

years = ["2020", "2030", "2040", "2050"]
def plot_total_capacities(df, ax, nodesData, techs, years):
    generation_capacities= df.loc[idx[nodesData, years, techs, :, "total"]]
    generation_capacities = generation_capacities.reset_index().groupby(["accYears", "techs"]).agg({"value": sum}).loc[idx[years,techs],:]
    generation_capacities = generation_capacities.unstack()
    generation_capacities.columns = generation_capacities.columns.get_level_values(1)
    generation_capacities.plot.bar(stacked=True, ax=ax,color=technology_colors)
    plt.xticks(rotation=0)

# generation capacities
generation_techs = ["CCGT_CH4", "GT_CH4", "PV", "Wind_onshore"]
fig, ax1 = plt.subplots(figsize=(10, 6))
fig.patch.set_facecolor(background_color)
ax1.set_facecolor(background_color)
plot_total_capacities(gen_capacities, ax1, "DE_model", generation_techs, years)
plt.legend(loc="upper left")
plt.ylabel("Total capacity in GW")
plt.title("Installed generator capacities of DE_model")
# %%
# storage capacities
stor_capacities = results["storage_caps"]
storage_techs = ["LiIon"]
fig, ax1 = plt.subplots(figsize=(10, 6))
fig.patch.set_facecolor(background_color)
ax1.set_facecolor(background_color)
plot_total_capacities(stor_capacities, ax1, "DE_model", storage_techs, years)
plt.legend(loc="upper left")
plt.ylabel("Total storage capacity in GWh")
plt.title("Installed storage capacities of DE_model")
# %%
gneration = results["commodity_balance_annual"]

years = ["2020", "2030", "2040", "2050"]
def plot_year_generation(df, ax, nodesData, techs, commodity, years):
    generation_capacities= df.loc[idx[nodesData, years, techs, commodity, "netto"]]
    generation_capacities = generation_capacities.reset_index() \
                            .astype({col: object for col in generation_capacities.index.names} ) \
                            .groupby(["accYears", "techs"]) \
                            .agg({"value": sum}) 
    generation_capacities = generation_capacities.unstack() / 1000
    generation_capacities.columns = generation_capacities.columns.get_level_values(1)
    generation_capacities.plot.bar(stacked=True, ax=ax,color=technology_colors)
    plt.xticks(rotation=0)

# generation capacities
generation_techs = ["CCGT_CH4", "GT_CH4", "PV", "Wind_onshore"]
fig, ax1 = plt.subplots(figsize=(10, 6))
fig.patch.set_facecolor(background_color)
ax1.set_facecolor(background_color)
plot_year_generation(gneration, ax1, "DE_model", generation_techs,"Elec", years)
plt.legend(bbox_to_anchor=(1.0, 0.70))
plt.ylabel("Total annual generation in TWh_el")
plt.title("Annual generation of DE_model")
# %%
fig, ax1 = plt.subplots(figsize=(10, 6))
fig.patch.set_facecolor(background_color)
ax1.set_facecolor(background_color)
plot_year_generation(gneration, ax1, "global", generation_techs,"Elec", years)
plt.legend(bbox_to_anchor=(1.0, 0.70))
plt.ylabel("Total annual generation in TWh_el")
plt.title("Annual generation of the whole model")
# %%
indicator_accounting = results["indicator_accounting_comp"]
fig, ax1 = plt.subplots(figsize=(10, 6))
fig.patch.set_facecolor(background_color)
ax1.set_facecolor(background_color)
def plot_emuissions_by_node(df, ax, nodesModel, years, indicator):
    emissions= df.loc[idx["global", "horizon", indicator, nodesModel, years, indicator], "value"]
    emissions = emissions.reset_index() \
                .astype({col: object for col in emissions.index.names} ) \
                .groupby("accYears_a") \
                .agg({"value": sum}) / 1000
    emissions.index.name = "Accounting year"
    emissions.plot.bar(stacked=True, ax=ax, color="#b7410e")
    ax.get_legend().remove()
    plt.xticks(rotation=0)
    plt.ylabel("CO2 equivalent in Mton")
    plt.title(f"Annual emissions per year in node {nodesModel} ")
plot_emuissions_by_node(indicator_accounting, ax1, "DE_model", ["2020","2030", "2040", "2050"], "Carbon")
# %%
indicator_accounting = results["indicator_accounting_comp"]
fig, ax1 = plt.subplots(figsize=(10, 6))
fig.patch.set_facecolor(background_color)
ax1.set_facecolor(background_color)
plot_emuissions_by_node(indicator_accounting, ax1, "IT_model", ["2020","2030", "2040", "2050"], "Carbon")
# %%
indicator_accounting = results["indicator_accounting_comp"]
fig, ax1 = plt.subplots(figsize=(10, 6))
fig.patch.set_facecolor(background_color)
ax1.set_facecolor(background_color)
plot_emuissions_by_node(indicator_accounting, ax1, "FR_model", ["2020","2030", "2040", "2050"], "Carbon")
# %%
indicator_accounting = results["indicator_accounting_comp"]
fig, ax1 = plt.subplots(figsize=(10, 6))
fig.patch.set_facecolor(background_color)
ax1.set_facecolor(background_color)
plot_emuissions_by_node(indicator_accounting, ax1, "CH_model", ["2020","2030", "2040", "2050"], "Carbon")
# %% [markdown]
#
# This concludes the tutorial. You should now have a fundamental understanding on how to use sources, sinks,
# converters, storages and transport networks in REMix. These build the basics for working with energy system models.
#
# In the following tutorials, specific functions will be introduced such as demand response modeling and the integration
# of electric vehicles.
