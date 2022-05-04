# REMix tutorials

This repository contains tutorials on building basic models in the energy system modeling framework REMix. This is done with Python (although the framework itself is written in GAMS).
To get started with the tutorials head over to https://miso.pages.gitlab.dlr.de/docs for the complete guides.

## Setup

To be able to do the tutorials, you need to have a working REMix installation on your machine. Make sure you follow the installation instructions on https://miso.pages.gitlab.dlr.de/docs/tutorials/tutorials-overview.html first.

After that, we recommend to set up a dedicated environment to run the REMix tutorials in. If you are using Anaconda, Miniforge or Mambaforge, you can use the tutorial_env.yaml to do so by executing

`conda env create -f tutorial_env.yaml`

in your Anaconda Powershell or 

`mamba env create -f tutorial_env.yaml`

in the Miniforge prompt (mambaforge).

## Tutorials

### Configuration

Before being able to run the tutorials on your local machine, you have to adopt the config_tutorials.md once to your individual setup. Usually (i.e. if you cloned the REMix repository and did not change file paths afterwards), this means changing the paths to your local GAMS installation.

Additionally, for the REMix tutorials to run successfully you need to make sure you configure the IDE of your choice (if you use one) that it runs from the directory of the file you are executing. Otherwise, the relative paths set will not work for you and you will have to adjust them.

### Tutorial files

Each REMix tutorial is split up in four different parts to simplify the learning experience. Each of these parts is a logical unit that stands and works for itself. The structure is as follows:

- part a: script to **build** the actual REMix data model
- part b: script to **run** the REMix data model
- part c: script with an example on how to **evaluate** REMix model results
- part d: **bonus** tasks for deeper model understanding

As a matter of fact, part a of the tutorials never needs to be executed itself. It is rather imported in the scripts of the other parts.

In addition to that, you will find three different file types in each tutorial folder. One is a common Python script (.py). This is the script used to created the iPython Notebook (.ipynb) and the PDF file via export. As such, all three files should be identic in content. If for some reason a script does not execute correctly on your machine, you will always have the possibility to check in the respective PDF what the expected behavior would be.

We recommend using the iPython Notebook to do the tutorial, since it provides easy means to directly interact with the model and visualize (intermediate) results on the spot.

### Basic tutorials
#### Tutorial 1: Basic model in REMix with electrical demand, conventional and renewable energy sources
 
#### Tutorial 2: Introducing storage technologies

#### Tutorial 3: Introducing a simple transmission grid for electricity
- Using grid segments for DC-optimal power flow networks

#### Tutorial 4: Electric vehicles

#### Tutorial 5: Demand response (HCG)

### Advanced concepts
#### Tutorial 6: Myopic and path optimization

#### Tutorial 7: Resilience

#### Tutorial 8: ...

