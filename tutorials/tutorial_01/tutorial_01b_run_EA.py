# %% [markdown]
# # Tutorial 1 - Part b: running the model
#
# In the first script of this tutorial (`tutorial_01a_build.py`), we configured our model and saved its parameters in
# the REMixStructure object `m`. In the following steps, `*.dat` files are written, which are used as inputs to the GAMS
# optimization. Both steps are explained in detail in this part b of the tutorial.

# %%
# loading model built in `tutorial_01a_build.py`
from tutorial_01a_build_EA import scenario, data_dir, model_dir, result_dir
from remix.framework.api.run import run_remix
from pathlib import Path
# %% [markdown]
# ## Appending the DataFrames
#
# In this section we collect the DataFrames from the previous sections and convert
# them to `*.dat` files inside the folder which was specified in the beginning. Also
# note that most of the DataFrames will be rounded to 3 digits automatically before
# writing the files.

# %%
# write all *.dat files to `tutorial_01/data/` by calling `write_remix_dat_files` method
if not Path(data_dir).exists():
    Path(data_dir).mkdir(exist_ok=True)
scenario.write(data_dir, format="dat")
# %% [markdown]
# ## Executing optimization model in GAMS
#
# In this section, the model we built above is finally executed and optimized using GAMS. We do that from this
# Python script using the function `run` from the REMixInstance. The model can also be optimized from
# a terminal of choice. To do this instead, open up a terminal and call `run_remixs` AFTER writing the .dat files:
#
# ```
# cd /path/to/tutorial_01/
# run_remix
# ```
#
# The (optional) arguments used in the GAMS call are explained below.

# %%
# running GAMS from Python script
run_remix(
    datadir=data_dir,
    resultdir=result_dir,
    resultfile="tutorial_01"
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
