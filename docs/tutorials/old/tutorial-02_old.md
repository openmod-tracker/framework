---
title: "Tutorial 2: Electrical demand and generation technologies"
lang: en-US
---

# Tutorial 2: Electrical demand and generation technologies

Starting from this tutorial, there will be two Jupyter notebooks, one for the user to work with and one containing the solution.
The solution should also contain additional comments to make it more understandable, however the working notebook
should already give sufficient hints on which commands to use to e.g. read in the csv timeseries.

In this tutorial you will become familiar with the concept of converter technologies as well as sources and sinks and get a first insight on how to use Python to run REMix and visualize results.
More specifically, you will implement an electrical demand for one of the model nodes and a gas turbine technology to satisfy it. Finally, you will run the model and evaluate some of the results. 

The basic structure of the notebook builds upon the first tutorial. However, the additional text descriptions now focus on the new elements which were not discussed yet.

## Setting the objective function and indicator bounds
Unlike in the first tutorial, this tutorial exemplifies how to provide the model with an objective function, such as the minimization of total system cost, and additional bounds, such as limitations on annual carbon emission.

For this tutorial we will use two different types of commodities---electricity (Elec in GWh_el) and methane (CH4 in GWh_ch)---an indicator for carbon dioxide emissions (C02 in tsd, t or kt) and one for system costs (Invest, Decom (for decommissioning), OMVar, OMFix, CarbonCost in mio. EUR or MEUR).
	
Indicators are used for general accounting inside the energy system. To this purpose, the indicator "SystemCost" is used to reflect the overall costs of the system. This indicator is calculated by summing up the individual cost indicators "Invest", "OMVar", "OMFix" and "FuelCost" and its objective values are defined as -1 to indicate that the objective is to minimize it. Similarly, a value of 1 would indicate a maximization. The value "global" for an indicator uses all the regions in the system (in this example DE, FR, CH, IT), whereas the value "horizon" takes into account all years in the set yearsToCalc (in this tutorial only 2030).


## Adding technologies
This section of the notebook will be used in this and the following tutorials to add new sources, sinks, converters, transport or storage technologies to the system modeled.


**Adding a demand time series**

To include a demand time series (in this tutorial for Germany only), we need to create model nodes (in this case the model node is called "DE") and have a file representing a timeseries included in this directory. The region name and year have to be included in the sets defined beforehand. The name for the source-sink technologies (here "Demand") can be freely chosen. Then we need to specify that the demand applies to the electrical commodity and that this time series needs to be matched exactly on an hour-per-hour level.
After creating the time series, we need to create a config file with the information that the created time series should go into the model as fixed profiles. 

**Adding a converter technology**

To add a new converter technology, the commodity produced, the technical parameters and the activities the technology can perform need to be specified.
In this example, we start off with a gas turbine (GT) to produce electricity and then add a new converter technology "GT_CH4" with a technical life time of 30 years and an upper activity of 100% for each unit which is built. Next we define how many units we already have in the system and the activities each of our new technologies can perform. For this example we define an activity called "Powergen" where we burn methane in order to produce electricity and have carbon dioxide as a by-product of the combustion process.

**Adding a source for fuels and a sink for carbon emissions**

Since the converter technology uses CH4 as a fuel, we need to allow the import of CH4 for the model region of Germany (DE). This is very similar to the source-sink technology we used for the electrical demand. However, in this case we want to be able to import an unlimited amount of fuel at a fixed price. By adding a lower profile of 0 we ensure the model cannot export fuel to generate profit.
Similar to the fuel source we need to specify a sink for our carbon emissions. In this case we need to use negative values since the carbon is leaving our frame of accounting. So we specify a lower sum of minus infinity (-inf) and an upper profile of 0 (meaning we are not allowed to extract carbon out of the atmosphere). By changing the condition from -inf to -100 we could also impose a carbon limit of 100 tsd. t of CO2. Or we could add a new indicator "CarbonCost" which accounts for the carbon flow out of the system and imposes an associated cost.


## Running the model
Unlike in the first tutorial, the model can be run and the results of the optimization can be found in the remix.gdx file in the results folder. Alternatively, you can use the Jupyter notebook for accessing the results/remix.gdx files via gamstransfer. After the run, you will be able to find out the total system costs and analyze how the system costs are split up between investment and fuel costs as well as how many gas turbines are required to fulfill the electricity demand at each hour of the year.

At the end of this tutorial, you should also be able to carry out two hands-on tasks, which involve limiting the number of a specific technology resulting in experiencing a situation of infeasibility of the model run, and adding a new more efficient technology to analyse how the system costs change.

In Tutorial 3 you will additionally learn how to add renewable energy sources to your model.
