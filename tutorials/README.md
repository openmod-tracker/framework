# REMix tutorials

This repository contains tutorials on building basic models in the energy system modeling framework
REMix. This is done with Python (although the framework itself is written in GAMS).
To get started with the tutorials head over to https://miso.pages.gitlab.dlr.de/docs for the complete
guides.

## Setup

To be able to do the tutorials, you need to have a working REMix installation on your machine.
Make sure you follow the installation instructions on https://miso.pages.gitlab.dlr.de/docs/tutorials/tutorials-overview.html first.

After that, we recommend to set up a dedicated environment to run the REMix tutorials in.
If you are using Anaconda, Miniforge or Mambaforge, you can use the tutorial_env.yaml to do so by executing

`conda env create -f tutorial_env.yaml`

in your Anaconda Powershell or 

`mamba env create -f tutorial_env.yaml`

in the Miniforge prompt (mambaforge).
 
## Tutorials

In each tutorial folder, you will find three different files. One is a common Python script (.py). This is the script used to created the iPython Notebook (.ipynb) and the PDF file via export. As such, all three files should be identic in content.

If for some reason the script does not execute correctly on your machine, you will always have the possibility to check in the PDF what the expected behavior would be.

We recommend using the iPython Notebook to do the tutorial, since it provides easy means to directly interact with the model and visualize (intermediate) results on the spot.

### Tutorial 1: Basic model in REMix with electrical demand, conventional and renewable energy sources
 
### Tutorial 2: Introducing storage technologies

### Tutorial 3: Introducing a simple transmission grid for electricity
- Using grid segments for DC-optimal power flow networks

### Tutorial 4: Electric vehicles

### Tutorial 5: Myopic and path optimization

### Tutorial 6: Demand response

### Tutorial 7: Resilience

### Tutorial 8: ...

