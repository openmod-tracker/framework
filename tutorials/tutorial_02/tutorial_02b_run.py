# %% [markdown]
# # Tutorial 2 - Part b: running the model
#
# For further explanations on what happens in this part of the model execution, refer to tutorial_01b_run.py.
# %%
# importing dependencies
import os
import sys
import pathlib
from misotools.misoio import runrealcmd
from tutorial_02a_build import m

# import the function to write out all *.dat files
p = pathlib.Path("../").absolute()
sys.path.append(p.as_posix())

from remixclasses import REMixDatFiles  # FIXME: maybe package one day and include in remixtools (misotools)
# initialize REMixDatFiles class
write_remix_dat_files = REMixDatFiles()

# loading paths to model directories from config.yaml (saved in base model)
model_dir = m.config["system"]["modelDirectory"]
data_dir = m.config["system"]["dataDirectory"]
result_dir = m.config["system"]["resultDirectory"]
gams_dir = m.config["system"]["gamsDirectory"]
os.environ["GAMS_DIR"] = gams_dir
# %%
# write all *.dat files to `tutorial_02/data/` directory by giving REMixStructure object "m" to write_remix_dat_files
write_remix_dat_files(m)

# running GAMS from a Python script
runrealcmd(
    "cd {} && gams run_miso.gms lo=3 --scendir={} --resultdir={} --resultfile=tutorial_02 --postcalc=1 --roundts=1 --names=1".format(
        model_dir,
        "tutorials/tutorial_02" + data_dir.split(".")[1],
        "tutorials/tutorial_02" + result_dir.split(".")[1],
    )
)

# %% [markdown]
# These few lines are everything that is needed to run a REMix model once the data is set up. For the evaluation of
# results head over to part c of this tutorial.
