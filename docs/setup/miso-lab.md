---
title: JupyterLab for REMix
lang: en-US
---

# Setting up the JupyterLab for REMix

## Setting up the Python environment for JupyterLab

Creating new Anaconda environments can be done via the "Anaconda Powershell Prompt" which should be installed on your computer by default. With the following lines we create a new environment called "lab" with a Python version of 3.9 and some required Python packages for plotting and data processing, as well as the package for JupyterLab itself.

```bash
# create a new environment at C:\Users\<user>\.conda\envs\lab
conda create -n lab Python=3.9 jupyterlab pyyaml xarray numpy pandas tabulate scipy networkx netcdf4 matplotlib basemap seaborn gdxcc gdxpds
```
Comment: Python 3.9 is in conflict with the basemap python version requirements. The installation did work with python version 3.7. The packages gdxcc, gdxpds were not found directly with conda but could be installed using pip, after activating the environment. In case of gdxpds, please install an older version (1.1.0) instead of the latest version (which is currently 1.2.0).

## Add Firefox to the Path environment variable

In order to call Firefox via the commandline and use it as default browser for JupyterLab we need to add it to the Path variable. This can be done by opening the Windows Menu and searching for the tool "Edit the system environment variables" or "Umgebungsvariablen für dieses Konto bearbeiten" depending on your Windows langugage. In the top section of environment variables four your user account you can modify the "Path" variable by double-clicking it, adding a new line with `C:\Program Files\Mozilla Firefox` and hitting OK to save the changes. If you start a new terminal you should be able to use the command `firefox` to start the browser.

## Start JupyterLab with working directory

Starting your newly created JupyterLab can be done in two ways. First you can open up a terminal, activate the lab environment and then start JupyterLab with arguments for the notebook directory and browser.

```bash
conda activate lab
jupyter lab --notebook-dir='C:\work\miso\miso-lab' --browser=firefox
```

Alternatively you can create a starting script at `C:\work\miso\start-miso-lab.bat` with the following content. This way just running the bat file will open up the JuypterLab.

```
%windir%\System32\WindowsPowerShell\v1.0\powershell.exe -ExecutionPolicy ByPass -NoExit -Command "& 'C:\ProgramData\Miniconda3\shell\condabin\conda-hook.ps1' ; conda activate lab ; jupyter lab --notebook-dir='C:\work\miso\miso-lab' --browser=firefox"
```

If everything works as intended, you are ready to begin your REMix journey! Continue the tutorial to learn how to create your own project or head over to the cookbook if you want to learn more about advanced components.
