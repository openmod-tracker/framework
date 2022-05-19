# %% [markdown]
# # Tutorial 4 - Part b: running the model
#
# For further explanations on what happens in this part of the model execution, refer to `tutorial_01b_run.py`.
# %%
# loading model built in `tutorial_04a_build.py`
from tutorial_04a_build import m

# importing other dependencies
from remixclasses import REMixStructure2DatFiles
from evaltools import run_remix_model

# initialize REMixStructure2DatFiles class
write_remix_dat_files = REMixStructure2DatFiles()

# loading necessary parameters
model_dir = m.config["system"]["modelDirectory"]
data_dir = m.config["system"]["dataDirectory"]
result_dir = m.config["system"]["resultDirectory"]
# %%
# write all *.dat files to `tutorial_04/data/` directory by giving REMixStructure object "m" to write_remix_dat_files
write_remix_dat_files(m)

# running GAMS from Python script
run_remix_model(
    modeldir=model_dir,
    datadir=data_dir,
    resultdir=result_dir,
    resultfile="tutorial_04",
    lo=3,
    names=1,
    postcalc=1,
    roundts=1,
)
