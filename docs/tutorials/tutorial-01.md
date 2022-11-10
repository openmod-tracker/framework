---
title: "101: A simple REMix model"
lang: en-US
---

# 101: A simple REMix model

In this first tutorial we will learn the very basics on how to set up a model
in REMix. We will also get introduced to the general structure of the tutorials.

We will have a look at how to define the model scope, how the Pandas package
of Python can be used to set up DataFrames and convert them to `*.dat` files
that are needed to run the model.

## Building the model (part a)

The model scope describes the fundamental dimensions (spatial and temporal) of
the model, e.g. which distinct regions and years are modeled. In our basic
tutorials, we will work with a four-region model.

In tutorial 101, we will include renewable energy sources (PV and wind onshore),
a conventional CCGT plant, an electrical demand and carbon accounting.

It might be good to know that although REMix provides a lot of features to
build a sophisticated energy system model, it will also run if you do not
provide a file for some features. Some features are needed for every model,
however (like setting an objective function).

In this and all other tutorials, we will use the
{class}`remix.framework.api.instance.Instance` class to store our model
parametrization in. As a result, you can find all parameters we set in that
object.

## Running the optimization (part b)

Part b describes in detail how a REMix model is run. There are two steps to it.

Firstly, the content of `Instance` is written out to `*.dat` files in the
`./data` directory. It is especially noteworthy that most values will be
rounded to three digits before writing out the `*.dat` files.

```{danger}
You should be aware of this since it can influence your results (e.g. if you
provide a loss factor of 0.0004, the model would round it to 0).
```

Secondly, the optimization is executed by calling the
{meth}`remix.framework.api.instance.Instance.run` method of `Instance`.
A detailed explanation is given on which command line arguments can be used to
customize the optimization output.

## Evaluating model results (part c)

The output of each REMix optimization run is a `*.gdx` file. In part c, we look
at how to read that into Pandas DataFrames and plot some exemplary results.

## Bonus tasks (part d)

The bonus tasks of tutorial 101 in the first two parts give an introduction into
error handling in REMix/GAMS. In the latter two tasks a new technology is
supposed to be added to the model and results to be compared for different
model setups.

```{figure} /img/REMix_tutorial101.svg
:align: center
Figure: Modeling overview for tutorial 101.
```