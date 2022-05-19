---
title: "Tutorial 1: A simple REMix model with power plants, electrical demand and carbon accounting"
lang: en-US
---

# Tutorial 1: A simple REMix model with power plants, electrical demand and carbon accounting

In this first tutorial we will learn the very basics on how to set up a model in REMix. We will also get introduced to the general structure of the tutorials.

We will have a look at how to define the model scope, how the Pandas package of Python can be used to set up DataFrames and convert them to `*.dat` files that are needed to run the model.

If you are not yet familiar with the basic functions of the pandas package, you can check out the 10-minute tutorial to try to get a little more accustomed to it: <https://pandas.pydata.org/pandas-docs/stable/user_guide/10min.html>

## Building the model (part a)

The model scope describes the fundamental dimensions (spatial and temporal) of the model, e.g. which distinct regions and years are modeled. In our basic tutorials, we will work with a four-region model.

In tutorial 1, we will include renewable energy sources (PV and wind onshore), a conventional CCGT plant, an electrical demand and carbon accounting.

It might be good to know that although REMix provides a lot of features to build a sophisticated energy system model, it will also run if you do not provide a file for some features. Some features are needed for every model, however (like setting an objective).

In this and all other tutorials, we will use the REMixStructure class to store our model parametrization in. As a result, you can find all parameters we set in the object `m`.

## Running the optimization (part b)

Part b describes in detail how a REMix model is run. There are two steps to it. 

Firstly, the content of the `REMixStructure` object `m` is written out to `*.dat` files in the `./data` directory. It is especially noteworthy that most values will be rounded to three digits before writing out the `*.dat` files. You should be aware of that since it can influence your results (e.g. if you provide a loss factor of 0.0004, the model will usually round it to 0).

Secondly, the optimization is executed by calling the `run_remix_model()` function. A detailed explanation is given on which command line arguments can be used to customize the optimization output.

## Evaluating model results (part c)

The output of each REMix optimization run is a `*.gdx` file. In part c, we look at how to read that in into Pandas DataFrames and plot some exemplary results.

## Bonus tasks (part d)

The bonus tasks of tutorial 1 in the first two parts give an introduction into error handling in REMix/GAMS. In the latter two tasks a new technology is supposed to be added to the model and results to be compared for different model setups.
