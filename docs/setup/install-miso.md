---
title: Installing REMix
lang: en-US
---

# Installing REMix

## Enable Python libraries in the GAMS installations

To make full use of all REMix features we need additional libraries such as `networkx` for the calculation of linear optimal power flow cycles based on the incidence matrices of the networks. The most straightforward way is to just install the required packages directly into the Python distribution which comes alongside the GAMS installation.

``` bash
# find the GMSPython folder 
cd /c/GAMS/36/GMSPython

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
# create a new environment at C:\Users\<user>\.conda\envs\remix (or your custom installation directory)
conda create -n remix Python=3.9 networkx pandas

# activate the new environment
conda activate remix

# install the GAMS libraries into the environment
python C:\GAMS\#VERSION#\apifiles\Python\api_39\setup.py install
```

The installation of the GAMS libraries into our `remix` environment in some cases might not finish correctly. A few protected files might not be copied. For your environment to run correctly, you have to do that manually. To do so, navigate to the Python `build/lib` directory of your local GAMS installation with the your desired Python version, e.g. `C:/GAMS/38/apifiles/Python/api_39/build/lib`. Besides others, you will find some files with the naming pattern `_...cc.pyd` in there. Copy them into the `Lib/site-packages/` directory of your `remix` environment, e.g. `C:mambaforge-data/envs/remix/Lib/site-packages/`. After you have done so, everything should run correctly.

We now still need to link GAMS to our newly created custom environment using a gamsconfig file. To do so, create a new file called `gamsconfig.yaml` in your GAMS directory (usually located at `C:\GAMS\#VERSION#\`) with the following content:

``` 
environmentVariables:
  - GMSPYTHONLIB:
      value: C:\Users\<user>\.conda\envs\remix\python39.dll
```

Remember to replace the `<user>` part with your actual personal DLR user name or to replace the entire file path in case your environment is  stored in another folder.

For older versions of GAMS you can find the instructions on how to link your Python environment in the 
[GAMS documentation](https://www.gams.com/latest/docs/UG_EmbeddedCode.html#UG_EmbeddedCode_UsingAnExternalPython3Installation)


## Setting up the REMix source code and tutorials

The current source code of REMix is versioned in the DLR GitLab repository. 
To download a copy, clone the repository to a folder of your choice.
This can be done by right-clicking and opening the git bash terminal at your preferred location.

For using the model and tutorials out-of-the-box the following folder structure is recommended: 

```
C:.
└───work
    └───remix
        └───remix-lab
```

To check out the model and the corresponding tutorials and tools you can use the git bash terminal:


``` bash
cd /c/work/remix/
git clone https://gitlab.dlr.de/remix/framework.git

cd /c/work/remix/lab
git clone https://gitlab.dlr.de/remix/tutorials.git
git clone https://gitlab.dlr.de/remix/tools.git
```

This should give you the following folder structure:

```
C:.
└───work
    └───remix
        ├───remix-plain
        │   ├───cla
        │   ├───model
        │   ├───testing
        │   ├───run_remix.gms
        │   └───...
        └───remix-lab
            ├───remix-tutorials
            │   ├───tutorial-01
            │   └───...
            └───remix-tools
                ├───remixio.py
                └───...
```

To test if everything was set up correctly you can run REMix from the terminal with the following commands.
The option lo=3 will print out GAMS feedback to the console, otherwise you will not get feedback in the console.
This will run an instance from the testing set in debug mode calculating only the first 8 hours of the year.

``` bash
cd /c/work/remix/framework/
gams run_remix.gms --datadir=testing/instances/ieee_dcopf/data --debug=1
```

This  should return the following objective value:

```
Optimal solution found
Objective:       133290.000000
```
