# %% [markdown]
# # Tutorial 1 - Part b: running the model
#
# In the first script of this tutorial (`tutorial_01a_model.py`), we configured our model and saved its parameters in
# the REMixStructure object "m". In the following steps, .dat files are written, which are used as inputs to the GAMS
# optimization. Both steps are explained in detail in this part b of the tutorial.

# %%
# importing dependencies
import os
import sys
import pathlib
from misotools.misoio import runrealcmd

# import the function to write out all *.dat files
p = pathlib.Path("../").absolute()
sys.path.append(p.as_posix())

from REMixClasses import REMixDatFiles  # FIXME: maybe package one day and include in remixtools (misotools)

# %% [markdown]
# ## Import of the model we built in tutorial_01a_model.py

# %%
# loading model built in tutorial_01a_model.py
from tutorial_01a_build import m

# loading necessary parameters
model_dir = m.config["system"]["modelDirectory"]
data_dir = m.config["system"]["dataDirectory"]
result_dir = m.config["system"]["resultDirectory"]
gams_dir = m.config["system"]["gamsDirectory"]
os.environ["GAMS_DIR"] = gams_dir
# %% [markdown]
# ## Appending the DataFrames
#
# In this section we collect the DataFrames from the previous sections and convert
# them to .dat files inside the folder which was specified in the beginning. Also
# note that most of the DataFrames will be rounded to 3 digits automatically before
# writing the files.

# %%
# write all *.dat files by just initialising class with filled REMixStructure object "m"
REMixDatFiles(m)
# %% [markdown]
# ## Executing optimization model in GAMS
#
# In this section, the model we built above is finally executed and optimized using GAMS. We do that from this
# Python script using the function "runrealcmd" from the REMix tools package. The model can also be optimized from
# a terminal of choice. To do this instead, open up a terminal and call the run_miso.gms file via the `gams`
# command, e.g.:
#
# ```
# cd /c/work/miso/miso-plain/
# gams run_miso.gms lo=3 --scendir=tutorials/tutorial_01/data/
# ```
#
# Be aware that the paths to the directories defined at the beginning of this tutorial are used to run the
# optimization. If the run fails, the reason might lie in a differing folder structure than defined in the REMix
# repository that you cloned.
#
# The (optional) arguments used in the GAMS call are explained below.

# %%
# create results directory if not existing yet
if not os.path.exists(result_dir):
    os.makedirs(result_dir)
# running GAMS from a Python script
runrealcmd(
    "cd {} && gams run_miso.gms lo=3 --scendir={} --resultdir={} --resultfile=tutorial_01 --postcalc=1 --roundts=1".format(
        model_dir,
        "tutorials/tutorial_01" + data_dir.split(".")[1],
        "tutorials/tutorial_01" + result_dir.split(".")[1],
    )
)
# %% [markdown]
# ### Explanation for command line arguments to GAMS function call
#
# `lo=3`: log option of GAMS; ensures that the output from GAMS will be visible in the terminal (`lo=4` will write out
# a log file)
#
# `--scendir=...` : instruction to look for *.dat files in a specific directory
#
# `--resultdir=...` : instruction to store the resulting *.gdx file in a specific directory
#
# `--resultfile=...` : allows to give a custom name to the output *.gdx file
#
# `--postcalc=1` : instruction to do a post-calculation
#
# `--names=1` : instruction to give out actual variable names in case of error messages
#
# `--roundts=1` : instruction to automatically round after-comma digits in large time series files where necessary to
# successfully read them in
#
# #### If the model is infeasible or a run crashes
#
# If you build a model on your own, it can always happen that it gets infeasible or the execution stops out of
# some other reason. In that case, you can refer to the `run_remix.lst` file and look for the error marker `****`.
#
# You can open that file in an editor (it will be stored in the model_dir) and look for the error message.
# Alternatively, you can also use the commandline tool grep to search for the pattern "**** Exec Error"  in the
# file to see what is wrong:
#
# `runrealcmd('grep "\*\*\*\* Exec Error" {}/run_remix.lst -C3'.format(model_dir))`
#
# You can try that out when doing the bonus tasks at the end of this tutorial.
#
#
# ### Evaluation of results
#
# This is everything needed to run a REMix model. If you are interested in an example on how to evaluate and interpret
# results, head over to part c of this tutorial. In part d, the bonus tasks, you will get an introduction to GAMS error
# handling and model extensions.
