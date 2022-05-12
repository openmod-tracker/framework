---
title: Installing REMix
lang: en-US
---

# Installing REMix

## Enable Python libraries in the GAMS installations

To make full use of all REMix features we need additional libraries such as networkx for the calculation of linear optimal power flow cycles based on the incidence matrices of the networks. The most straightforward way is to just install the required packages directly into the Python distribution which comes alongside the GAMS installation.

``` bash
# find the GAMSPython folder 
cd /c/GAMS/34/GMSPython

# download the python script to install pip
curl https://bootstrap.pypa.io/get-pip.py > get-pip.py

# run install pip with the GAMS Python executable
./python get-pip.py

# use pip to install the required packages
./Scripts/pip install networkx
```

## Alternative: Use GAMS with an external Python environment

Alternatively you can also create a standalone Python environment to be used in the GAMS-embedded code sections, however this way is currently not recommended due to being more error-prone.

``` bash
# create a new environment at C:\Users\<user>\.conda\envs\miso (or your custom installation directory)
conda create -n miso Python=3.6 networkx pandas

# activate the new environment
conda activate miso

# install the GAMS libraries into the environment
python C:\GAMS\34\apifiles\Python\api_36\setup.py install           # for newer installations of GAMS (>=34)

# ALTERNATIVE: only for older installations of GAMS (<34)
python C:\GAMS\win64\32.1\apifiles\Python\api_36\setup.py install
```

For newer versions of networkx and pandas it might be necessary to run `pip install dataclasses` additionally for the miso environment to properly run.

Starting with GAMS version 31.2, it is possible to link to a custom environment using the `gamsconfig.yaml` file. 
Create a new file called `gamsconfig.yaml` in your GAMS directory (usually located at C:\GAMS\win64\version#\ or C:\GAMS\version#\) with the following content:

``` 
environmentVariables:
  - GMSPYTHONLIB:
      value: C:\Users\<user>\.conda\envs\miso\python36.dll
```
Remember to replace the `<user>` part with your actual personal DLR user name or to replace the entire file path when your environment is  stored in another folder.

For older versions of GAMS you can find the instructions on how to link your Python environment in the 
[GAMS documentation](https://www.gams.com/latest/docs/UG_EmbeddedCode.html#UG_EmbeddedCode_UsingAnExternalPython3Installation)


## Setting up the REMix source code and tutorials

The current source code of REMix is versioned in the DLR GitLab repository. To download a copy, clone the repository to a folder of your choice.
This can be done by right-clicking and opening the git bash terminal at your preferred location.

For using the model and tutorials out-of-the-box the following folder structure is recommended: 

```
C:.
└───work
    └───miso
        └───miso-lab
```

To check out the model and the corresponding tutorials and tools you can use the git bash terminal:


``` bash
cd /c/work/miso/
git clone https://gitlab.dlr.de/miso/miso-plain.git

cd /c/work/miso/miso-lab
git clone https://gitlab.dlr.de/miso/miso-tutorials.git
git clone https://gitlab.dlr.de/miso/miso-tools.git
```

This should give you the following folder structure:

```
C:.
└───work
    └───miso
        ├───miso-plain
        │   ├───cla
        │   ├───model
        │   ├───testing
        │   ├───run_miso.gms
        │   └───...
        └───miso-lab
            ├───miso-tutorials
            │   ├───tutorial-01
            │   └───...
            └───miso-tools
                ├───misoio.py
                └───...
```

To test if everything was set up correctly you can run MISO from the terminal with the following commands.
The option lo=3 will print out GAMS feedback to the console, otherwise you will not get feedback in the console.
This will run the default data directory (miso-plain/data) in debug mode calculating only the first 8 hours of the year.

``` bash
cd /c/work/miso/miso-plain/
gams run_miso.gms --datadir=testing/instances/ieee_dcopf/data --debug=1
```

This  should return the following objective value:

```
Optimal solution found
Objective:       133290.000000
```
