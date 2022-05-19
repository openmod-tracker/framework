# REMix tutorials

This repository contains tutorials on building basic models in the energy system modeling framework REMix. This is done with Python (although the framework itself is written in GAMS).
To get an overview and quick introduction of the tutorial content, head over to https://miso.pages.gitlab.dlr.de/docs/tutorial-overview.html for the complete guides.

## Setup

To be able to do the tutorials, you need to have a working REMix installation on your machine. Make sure you follow the installation instructions on https://miso.pages.gitlab.dlr.de/docs/setup/install-miso.html first.

After that, we recommend to set up a dedicated environment to run the REMix tutorials in. If you are using Anaconda, Miniforge or Mambaforge, you can use the tutorial_env.yaml to do so by executing

`conda env create -f tutorial_env.yaml`

in your Anaconda Powershell or

`mamba env create -f tutorial_env.yaml`

in the Miniforge prompt (mambaforge).

This will create the `remixtutorials` environment on your system, in which you have to copy the GAMS Python files to complete the setup. This can be done as follows from your terminal (for Python 3.9):

```
set SETUPTOOLS_USE_DISTUTILS=stdlib
cd C:/GAMS/<GAMS_version_number>/apifiles/Python/api_39
C:/<path_to_envs_folder>/envs/remixtutorials/python.exe setup.py install
```

If needed, visit https://www.gams.com/latest/docs/API_PY_TUTORIAL.html#PY_COPY_GAMS_FILES_TO_PYTHON_INSTALLATION for a more detailed explanation.

## Tutorials

After completing the Setup section, you are ready to start with the REMix tutorials in this directory.

### Configuration

Before being able to run the tutorials on your local machine, you might have to adopt the config_tutorials.md once to your individual setup. Usually—i.e. (1) if you cloned the REMix repository and did not change file paths afterwards; and (2) if you set you system environment variables for GAMS according to the instructions (https://miso.pages.gitlab.dlr.de/docs/setup/requirements.html)—, you can keep it as it is.

Additionally, for the REMix tutorials to run successfully you need to make sure you configure the IDE of your choice (if you use one) that it runs from the directory of the file you are executing. Otherwise, the relative paths set will not work for you and you will have to adjust them.

### Tutorial files

Each REMix tutorial is split up in four different parts to simplify the learning experience. Each of these parts is a logical unit that stands and works for itself. The structure is as follows:

- part a: script to **build** the actual REMix data model
- part b: script to **run** the REMix data model
- part c: script with an example on how to **evaluate** REMix model results
- part d: **bonus** tasks for deeper model understanding

As a matter of fact, part a of the tutorials never needs to be executed itself. It is rather imported in the scripts of the other parts.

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
