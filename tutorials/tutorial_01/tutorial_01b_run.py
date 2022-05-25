# %% [markdown]
# # Tutorial 1 - Part b: running the model
#
# In the first script of this tutorial (`tutorial_01a_model.py`), we configured our model and saved its parameters in
# the REMixStructure object `m`. In the following steps, `*.dat` files are written, which are used as inputs to the GAMS
# optimization. Both steps are explained in detail in this part b of the tutorial.

# %%
# loading model built in `tutorial_01a_build.py`
from tutorial_01a_build import m

# importing dependencies
from remixclasses import REMixStructure2DatFiles
from evaltools import run_remix_model

# %% [markdown]
# ## Import of the model we built in tutorial_01a_model.py

# %%
# initialize REMixStructure2DatFiles class
write_remix_dat_files = REMixStructure2DatFiles()

# loading necessary parameters
model_dir = m.config["system"]["modelDirectory"]
data_dir = m.config["system"]["dataDirectory"]
result_dir = m.config["system"]["resultDirectory"]
# %% [markdown]
# ## Appending the DataFrames
#
# In this section we collect the DataFrames from the previous sections and convert
# them to `*.dat` files inside the folder which was specified in the beginning. Also
# note that most of the DataFrames will be rounded to 3 digits automatically before
# writing the files.

# %%
# write all *.dat files to `tutorial_01/data/` by giving REMixStructure object `m` to `write_remix_dat_files`
write_remix_dat_files(m)
# %% [markdown]
# ## Executing optimization model in GAMS
#
# In this section, the model we built above is finally executed and optimized using GAMS. We do that from this
# Python script using the function `run_remix_model` from the REMix pytools. The model can also be optimized from
# a terminal of choice. To do this instead, open up a terminal and call the `run_remix.gms` file via the `gams`
# command, e.g.:
#
# ```
# cd /c/work/remix/framework
# gams run_remix.gms lo=3 --scendir=tutorials/tutorial_01/data
# ```
#
# Be aware that the paths to the directories defined at the beginning of this tutorial are used to run the
# optimization. If the run fails, the reason might lie in a differing folder structure than defined in the REMix
# repository that you cloned.
#
# The (optional) arguments used in the GAMS call are explained below.

# %%
# running GAMS from Python script
run_remix_model(
    modeldir=model_dir,
    datadir=data_dir,
    resultdir=result_dir,
    resultfile="tutorial_01",
    lo=3,
    postcalc=1,
    roundts=1,
)

# %% [markdown]
# ### Explanation for command line arguments to GAMS function call
#
# `lo=3` : log option of GAMS; ensures that the output from GAMS will be visible in the terminal (`lo=4`
#          will write out a log file)
#
# `modeldir` : path to model directory (can be set relative or absolute)
#
# `datadir` : instruction to look for `*.dat` files in a specific directory
#
# `scendir` : instruction to look for `*.dat` files in a specific directory; REMix-default: data directory
#
# `resultdir` : instruction to store the resulting `*.gdx` file in a specific directory
#
# `resultfile` : allows to give a custom name to the output `*.gdx` file
#
# `postcalc` : instruction whether to do a post-calculation; REMix-default: 1
#
# `names` : instruction to give out actual variable names in case of error messages; REMix-default: 0
#
# `roundts` : instruction to automatically round after-comma digits in large time series files where necessary to
# successfully read them in; REMix-default: 0
#
# `keep` : keeps temporary folder with `*.csv` files built during the model run, might be interesting for debugging
# purposes; REMix-default: 0
#
#
# #### If the model is infeasible or a run crashes
#
# If you build a model on your own, it can always happen that it gets infeasible or the execution stops out of
# some other reason. In that case, you can refer to the `run_remix.lst` file and look for the error marker `****`.
#
# You can open that file in an editor (it will be stored in the model_dir) and look for the error message.
# Alternatively, you can also use the commandline tool grep to search for the pattern "**** Exec Error"  in the
# file to see what is wrong.
#
#
# ### Evaluation of results
#
# This is everything needed to run a REMix model. If you are interested in an example on how to evaluate and interpret
# results, head over to part c of this tutorial. In part d, the bonus tasks, you will get an introduction to GAMS error
# handling and model extensions.
