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
# loading model built in tutorial_01a_model.py
from tutorial_03a_build import m

result_dir = m.config["system"]["resultDirectory"]

# define often-used shortcut
idx = pd.IndexSlice
# %%
# read in the output *.gdx file from the optimization in GAMS
dfs_results = oREMixGDX(filePath=result_dir + "tutorial_03.gdx")
# %% [markdown]
# ### Evaluating converter capacities

# %%
# convert converter capacities to a Pandas DataFrame
df_caps = dfs_results["converter_caps"].to_dataframe("").copy()
df_caps.loc[idx[:, :, :, "Elec", "total"], :]

# %%
# We can now check the installed connection capacities between the different model nodes. This is done in a similar fashion as with the converter capacities.
result_transport_caps = dfs_results["transport_line_caps"].to_dataframe("").copy()
# result_transport_caps = result_transport_caps.set_index(list(result_transport_caps.columns[:-1]))
result_transport_caps = result_transport_caps[result_transport_caps > 0.01].dropna() # Remove all capacities with less than 10 MW
result_transport_caps.loc[idx[:,:,:,:,:,"Elec","total"], idx[:]].round(2)


# %% [markdown]
# ### Evaluating generation profiles with storage possibility
#
# In this tutorial, we are having a look at the generation profiles to evaluate the use of batteries in the model
# we have set up. We are using it for the weeks with the highest and lowest usage of batteries. Additionally,
# we are also plotting the respective storage levels during these weeks.

# %%
# convert commodity balances to a Pandas DataFrame
df_commodities = dfs_results["commodity_balance"].to_dataframe("").copy()

# filter for all electricity balances
df_elec = (
    df_commodities.loc[idx[:, "DE_model", "2030", :, "Elec"], :]
    .dropna()
    .groupby(["timeModel", "techs"])
    .sum()
    .unstack("techs")
    .fillna(0)
)
df_elec.columns = df_elec.columns.get_level_values(1)
df_elec = df_elec.loc[:, (df_elec != 0).any()]  # drop columns with only zeros
# %%
# electricity demand
df_demand = df_elec.copy().loc[idx[:], "Demand"]

# generating electricity
df_positive = df_elec.copy().drop(columns=["Demand"])
df_positive = df_positive[df_positive > 0].fillna(0)

# consuming electricity
df_negative = df_elec.copy().drop(columns=["Demand"])
df_negative = df_negative[df_negative < 0].fillna(0)
# %%
# Finding out the week with the highest / lowest usage of lithium-ion batteries can be done by applying a rolling mean
# with an interval of 168 hours (the result of the calculation outputs the last hour of the interval).
print(
    "The week with the highest usage of lithium-ion batteries ends in hour {}.".format(
        df_positive[["Battery"]].sum(axis=1).rolling(168).mean().argmax()
    )
)
print(
    "The lowest usage is in the week before hour {}.".format(
        df_positive[["Battery"]].sum(axis=1).rolling(168).mean().argmin()
    )
)
# %%
# reading in data for plotting storage levels
df_storlvl = dfs_results["storage_level_out"].to_dataframe("").copy()
df_storlvl = df_storlvl.unstack(3).droplevel([1, 2, 3])
df_storlvl.columns = df_storlvl.columns.get_level_values(1)
# %%
# week with the highest usage of batteries
timeslice = range(8692 - 168, 8692)

fig, ax1 = plt.subplots(figsize=(10, 6))
ax1.set_title("Week with the highest usage of batteries")
df_positive.iloc[timeslice].plot.area(stacked=True, ax=ax1)
plt.legend(loc=(0.0, 1.05))
plt.ylabel("Generation in GWh_el")

ax2 = ax1.twinx()
df_demand.iloc[timeslice].mul(-1).plot(kind="line", stacked=True, ax=ax2, color="black")
plt.legend(loc=(0.8, 1.05))
plt.ylabel("Demand in GWh_el")
ax2.set_ylim(ax1.get_ylim())

fig.subplots_adjust(bottom=0.1 * df_demand.index.nlevels)
# %%
# plotting the storage level during the week with the highest battery usage
fig, ax1 = plt.subplots(figsize=(10, 6))
ax1.set_title("Storage level during week with the highest usage of batteries")
df_storlvl.iloc[timeslice].plot.line(stacked=True, ax=ax1)
plt.legend(loc=(0.0, 1.05))
plt.ylabel("Storage level in GWh_el")

fig.subplots_adjust(bottom=0.1 * df_storlvl.index.nlevels)
# %%
# week with the lowest usage of batteries
timeslice = range(714 - 168, 714)

fig, ax1 = plt.subplots(figsize=(10, 6))
ax1.set_title("Week with the lowest usage of batteries")
df_positive.iloc[timeslice].plot.area(stacked=True, ax=ax1)
plt.legend(loc=(0.0, 1.05))
plt.ylabel("Generation in GWh_el")

ax2 = ax1.twinx()
df_demand.iloc[timeslice].mul(-1).plot(kind="line", stacked=True, ax=ax2, color="black")
plt.legend(loc=(0.8, 1.05))
plt.ylabel("Demand in GWh_el")
ax2.set_ylim(ax1.get_ylim())

fig.subplots_adjust(bottom=0.1 * df_demand.index.nlevels)
# %%
# plotting the storage level during the week with the lowest battery usage
fig, ax1 = plt.subplots(figsize=(10, 6))
ax1.set_title("Storage level during week with the lowest usage of batteries")
df_storlvl.iloc[timeslice].plot.line(stacked=True, ax=ax1)
plt.legend(loc=(0.0, 1.05))
plt.ylabel("Storage level in GWh_el")

fig.subplots_adjust(bottom=0.1 * df_storlvl.index.nlevels)
plt.show()
# %% [markdown]
# This concludes tutorial_02. To get some more insights into REMix, you might want to have a look at the bonus tasks.
# Some examples are given on how to extend the model.
