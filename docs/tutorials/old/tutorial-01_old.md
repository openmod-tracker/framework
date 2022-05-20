---
title: "Tutorial 1: Introduction to the Jupyter notebooks"
lang: en-US
---

# Tutorial 1: Introduction to the Jupyter notebooks

This tutorial showcases the general workflow on how to use jupyter notebooks in order to parametrize datasets for the REMix model and execute the model. Tutorial 1 is meant to guide you through the jupyter notebook which works as a basis for the tutorials to come.

## General model setup

The tutorials will introduce the different steps to run a model in REMix, which include:

* Defining the model scope
* Setting an objective function and indicator bounds
* Adding technologies to the model
* Appending dataframes and converting them to .dat files
* Running the model
* Evaluating results

In this tutorial you will learn how to define the model scope, how to append the dataframes and convert them to .dat files and how to run the model.  

## Defining the model scope
The model scope describes the fundamental dimensions (spatial and temporal) of the model, e.g. which distinct regions and years are modelled.

**Spatial scope**
* nodesData - describes the regions for which input data is provided such as time series and capacities for power plants
* nodesModel - describes the model regions which can be the same as the data regions if the optimization should be done in full resolution. However, these can also be aggregated regions such as BeNeLux for the aggregation of Belgium, the Netherlands and Luxembourg
* df_nodesAggr - describes the aggregation mapping for data to model regions. This can be a 1:1 mapping or a n:1 mapping if multiple data regions should be summed up to a model region (as defined in nodesModel)

**Temporal scope**
* years - the individual years which can be modeled for historical and new power plants
* yearsToCalc - the years which should be optimized during the run. For now, we only use a single year to be optimized.


## Appending dataframes and converting them to .dat files
For the creation and manipulation of dataframes, the Python pandas package is used. For example, to manipulate pandas dataframes we will typically use the pd.DataFrame class. In the following tutorials, we will use the pd.MultiIndex.from_product method to generate a multi-index dataframe. If you are not yet familiar with the basic functions of the pandas package, you can check out the 10-minute tutorial on its documentation: <https://pandas.pydata.org/pandas-docs/stable/user_guide/10min.html>

All dataframes created in the previous section, which in this tutorial are limited to the files for converter technologies and indicators for accounting, need to be converted to .dat files before the model run. In later tutorials this list of dataframes to append and convert to .dat files will be expanded to accommodate different technologies. 

Note: If you do not provide a file, REMix will just ignore this given feature and run anyway with the available files. Also note that most of the dataframes will be rounded to 3 digits automatically before writing the files.


## Running the model
After all data has been successfully exported, the model can be run with the new dataset. By default, the model run in this tutorial will crash with an error during the execution phase as no optimization target has been specified. Running the model will therefore result in an error message indicating that no objective function has been set. Checking the run_remix.lst file for the Error marker "\*\*\*\*" will allow you to identify the error message.


In Tutorial 2 you will learn how to add an objective function to the optimization and how to add some technologies and timeseries to create a proper optimization model.
