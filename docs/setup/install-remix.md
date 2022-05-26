---
title: Installing REMix
lang: en-US
---

# Installing REMix

## Enable Python libraries in the GAMS installations

To make full use of all REMix features we need additional libraries such as `networkx` for the calculation of linear optimal power flow cycles based on the incidence matrices of the networks. The most straightforward way is to just install the required packages directly into the Python distribution which comes alongside the GAMS installation.

``` bash
# find the GMSPython folder 
cd /c/GAMS/#GAMSVERSION#/GMSPython

# download the python script to install pip
curl https://bootstrap.pypa.io/get-pip.py > get-pip.py

# run install pip with the GAMS Python executable
./python get-pip.py

# use pip to install the required packages
./Scripts/pip install networkx
```

## Alternative: Use GAMS with an external Python environment

Alternatively you can also create a standalone Python environment to be used in the GAMS-embedded code sections.

``` bash
# create a new environment at C:\Users\<user>\.conda\envs\remix (or your custom installation directory)
conda create -n remix Python networkx pandas

# activate the new environment
conda activate remix

# install the GAMS libraries into the environment
set SETUPTOOLS_USE_DISTUTILS=stdlib
C:/<path_to_envs_folder>/envs/remix/python.exe C:/GAMS/#GAMSVERSION#/apifiles/Python/api_#PYTHONVERSION#/setup.py install
```

We now still need to link GAMS to our newly created custom environment using a gamsconfig file. To do so, create a new file called `gamsconfig.yaml` in your GAMS directory (usually located at `C:\GAMS\#GAMSVERSION#\`) with the following content:

``` 
environmentVariables:
  - GMSPYTHONLIB:
      value: C:\Users\<user>\.conda\envs\remix\python#PYTHONVERSION#.dll
```

Remember to replace the `<user>` part with your actual personal user name and `#PYTHONVERSION#` with the respective numbre or to replace the entire file path in case your environment is stored in another folder. 

For older versions of GAMS you can find the instructions on how to link your Python environment in the 
[GAMS documentation](https://www.gams.com/latest/docs/UG_EmbeddedCode.html#UG_EmbeddedCode_UsingAnExternalPython3Installation)


## Setting up the REMix source code and tutorials

The current source code of REMix is versioned in the DLR GitLab repository. 
To download a copy, clone the repository to a folder of your choice.
This can be done by right-clicking and opening the Git Bash at your preferred location.

The following will check out the REMix model framework and the corresponding tutorials and tools:


``` bash
cd /c/work/remix/
git clone https://gitlab.dlr.de/remix/framework.git
```

This should give you the following folder structure:

```
C:.
└───work
    └───remix
        ├───framework
            ├───cla
            ├───docs
            ├───source
            ├───testing
            ├───tutorials
            ├───run_remix.gms
            └───...
```

To test if everything was set up correctly you can run REMix from the terminal with the following commands.
This will run an instance from the testing set in debug mode (=calculating only the first 8 hours of the year).

```bash
cd /c/work/remix/framework/
gams run_remix.gms --scendir=testing/transport/ieee_dcopf/data --debug=1
```

This  should return the following objective value: 133290.000000

N.B.: This does not work in the Windows Command Prompt. Use the Git Bash or another shell instead.


## Additional remark

To later run your own projects with REMix, the following folder structure is recommended: 

```
C:.
└───work
    └───remix
        └───framework
        └───projects
```

Optimal solution found
Objective:       133290.000000
```
