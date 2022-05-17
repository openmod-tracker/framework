# %% [markdown]
# # Tutorial 3 - Part c: evaluation of results
#
# As in tutorial_01, we want to have a quick look at the optimization results. The first part will be an overview of
# installed capacities again, in the second part we will have a look at the influence that the battery has on the
# generation profiles.

# %%
# importing dependencies
import pandas as pd
import matplotlib.pyplot as plt
from misotools.remixgdx import oREMixGDX
from misotools.remixmaps import plot_network, plot_choropleth # needs to be freed from basemap ("ImportError: cannot import name 'dedent'")
# loading model built in tutorial_01a_model.py
from tutorial_03a_build import m

result_dir = m.config["system"]["resultDirectory"]

# define often-used shortcut
idx = pd.IndexSlice
# %%
# read in the output *.gdx file from the optimization in GAMS
results = oREMixGDX(filePath=result_dir + "/tutorial_03.gdx")
# %% [markdown]
# ### Evaluating converter capacities
result_caps = results["converter_caps"].to_dataframe("Value")
result_caps = result_caps[result_caps > 0.01].dropna() # Remove all capacities with less than 10 MW
result_caps.loc[idx[:,:,:,"Elec","total"], idx[:]].round(2)
print(result_caps)
# %%
# We can now check the installed connection capacities between the different model nodes. This is done in a similar fashion as with the converter capacities.
result_transport_caps = results["transport_line_caps"].to_dataframe("Value")
result_transport_caps.loc[idx[:,:,:,:,:,"Elec","total"], idx[:]].round(2)
print(result_transport_caps)
# %%
# To get a feeling on where we benefit from the electrical network, we can check the annual transferred energy between model nodes. Since the network contains information on the direction of flows, we need to also account for the direction. The energy flow from model region A (nodesModel) to B (nodesModel_a) is defined as positive, whereas the flow from B to A is accounted negative. With the "balanceType" entry we can check for the individual flows from A to B (positive), flows from B to A (negative), annual sum of directed flows (netto = positive + negative), annual sum of energy transferred (brutto = positive - negative), or line utilization (flh = brutto / line capacity).
result_transport_flows = results["transport_line_flows_annual"].to_dataframe(name='Value')
result_transport_flows = result_transport_flows[result_transport_flows.abs() > 0.1].dropna() # Remove all flows with less than 0.1 GWh
result_transport_flows.loc[idx[:,:,:,:,:,"Elec","netto"], :].div(1e3).round(2) # Convert to TWh
print(result_transport_flows)

# %%
#  We identified Switzerland as the main importing country, so we can further check the behavior of the hourly electricity supply.
commodities = results["commodity_balance"].to_dataframe(name='Value')

elec_CH = commodities.loc[idx[:,"CH_model","2030",:,"Elec"], :].groupby(["timeModel","techs"]).sum().unstack("techs")

demand_CH = elec_CH.loc[:, idx[:, "Demand"]]
demand_CH.columns = demand_CH.columns.get_level_values(1)

positive_CH = elec_CH.drop(columns=("Value", "Demand"))
positive_CH = positive_CH[positive_CH > 0].fillna(0)
positive_CH.columns = positive_CH.columns.get_level_values(1)

negative_CH = elec_CH.drop(columns=("Value", "Demand"))
negative_CH = negative_CH[negative_CH < 0].fillna(0)
negative_CH.columns = negative_CH.columns.get_level_values(1)
# %%
# Finding out the week with the highest / lowest usage of HVDC
# (The result of the calculation outputs the last hour of the interval)
last_hour_max = positive_CH[["HVDC"]].sum(axis=1).rolling(168).mean().argmax()
last_hour_min = positive_CH[["HVDC"]].sum(axis=1).rolling(168).mean().argmin()


#%% 
timeslice = range(last_hour_max-168, last_hour_max)

fig, ax1 = plt.subplots(figsize=(10, 6))
positive_CH.iloc[timeslice].plot.area(stacked=True, ax=ax1)
plt.legend(loc='upper left')
plt.ylabel("Generation in GWh_el")
    
ax2 = ax1.twinx()
demand_CH.iloc[timeslice].mul(-1).plot(kind='line',stacked=True, ax=ax2, color="black")
plt.legend(loc='upper right')
plt.ylabel("Demand in GWh_el")
ax2.set_ylim(ax1.get_ylim())

fig.subplots_adjust(bottom=.1*demand_CH.index.nlevels)
plt.show()

# %%
 # map defaults and options
shp_file = "../_input/tutorial"
shp_attrcol = "ISO"

lat = [ 35., 57.]
lon = [-6., 20.]

centroids = {"FR": ( 2.34, 47.15), 
             "DE": (10.18, 51.35),
             "IT": (12.80, 42.61),
             "CH": ( 8.17, 46.86)
            }

plt.rcParams.update({'figure.autolayout': True}) # use tight_layout
plt.rcParams.update({'figure.titlesize': 20}) # size suptitle
plt.rcParams.update({'figure.dpi': 75}) # size suptitle
plt.rcParams.update({'savefig.dpi': 300}) # dpi
plt.rcParams.update({'font.size': 16}) # default font size
plt.rcParams.update({'axes.titlesize': 20}) # title size per subplot
plt.rcParams.update({'axes.labelsize': 18}) # label size colormap

figsize_dual = (13.,6)
figsize_single = (7.5,6)

df_annual = results["commodity_balance_annual"].to_dataframe("Value")
df_annual = df_annual.reset_index().replace(
    {'CH_model': 'CH',
     "DE_model": "DE", 
     "FR_model": "FR", 
     "IT_model": "IT"}).set_index(df_annual.index.names)
df_annual = df_annual.loc[idx[["DE", "CH", "FR", "IT"],"2030",:,"Elec","netto"]]

map_pv = df_annual.loc[idx[:,:,"PV"], idx[:]].groupby("accNodesModel").sum().div(1e3)
map_wind = df_annual.loc[idx[:,:,"Wind_onshore"], idx[:]].groupby("accNodesModel").sum().div(1e3)

# fig = plt.figure(figsize=figsize_dual)
# ax1 = fig.add_subplot(121)
# plot_choropleth(map_pv, shp_file, shp_attrcol, lat, lon, title="Power generation from PV", clabel="Energy in TWh", cmap="Oranges", ax=ax1)
# ax2 = fig.add_subplot(122)
# plot_choropleth(map_wind, shp_file, shp_attrcol, lat, lon, title="Power generation from wind", clabel="Energy in TWh", cmap="Blues", ax=ax2)
# plt.show()


n2n_flow = results["transport_line_flows_annual"].to_dataframe('Value')
n2n_flow = n2n_flow.reset_index().replace(
    {'CH_model': 'CH',
     "DE_model": "DE", 
     "FR_model": "FR", 
     "IT_model": "IT"}).set_index(n2n_flow.index.names)
n2n_flow = n2n_flow[n2n_flow != 0].dropna(how="all")

flow_elec = n2n_flow[n2n_flow != 0].loc[idx[:,:,:,:,:,"Elec","netto"]].dropna().groupby(["nodesModel", "nodesModel_a"]).sum().div(1e3).abs()
flow_elec = flow_elec[flow_elec > 0.1]
flow_flh = n2n_flow[n2n_flow != 0].loc[idx[:,:,:,:,:,"Elec","flh"]].dropna().groupby(["nodesModel", "nodesModel_a"]).sum().abs()
flow_flh = flow_flh[flow_flh > 10]

fig = plt.figure(figsize=figsize_dual)
ax1 = fig.add_subplot(121)
plot_network(flow_elec, shp_file, shp_attrcol, lat, lon, centroids=centroids, title="Annual netto transmission", clabel="Energy in TWh", cmap="Greens", ax=ax1, cbar=True)
ax2 = fig.add_subplot(122)
plot_network(flow_flh, shp_file, shp_attrcol, lat, lon, centroids=centroids, title="Annual full load hours", clabel="Full load hours", cmap="Reds", ax=ax2, cbar=True, limits=[0, 8760])
plt.show()

 # This concludes the fifth tutorial! You should now have a fundamental understanding on how to use sources, sinks, converters, storages and transport networks in MISO. These build the basics for working with energy system models. In the following tutorials, specific functions will be introduced such as demand response modeling, the integration of electric vehicles and the resilience module of MISO.