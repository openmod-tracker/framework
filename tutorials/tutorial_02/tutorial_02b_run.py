# %% [markdown]
# # Tutorial 2 - Part b: running the model
#
# For further explanations on what happens in this part of the model execution, refer to `tutorial_01b_run.py`.
# %%
# loading model built in `tutorial_02a_build.py`
from tutorial_02a_build import m

# importing other dependencies
from remixclasses import REMixStructure2DatFiles
from evaltools import run_remix_model

# initialize REMixStructure2DatFiles class
write_remix_dat_files = REMixStructure2DatFiles()

# loading paths to model directories from `config_tutorials.yaml` (saved in base model)
model_dir = m.config["system"]["modelDirectory"]
data_dir = m.config["system"]["dataDirectory"]
result_dir = m.config["system"]["resultDirectory"]
# %%
# write all *.dat files to `tutorial_02/data/` directory by giving REMixStructure object "m" to write_remix_dat_files
write_remix_dat_files(m)

# running GAMS from Python script
run_remix_model(
    modeldir=model_dir,
    datadir=data_dir,
    resultdir=result_dir,
    resultfile="tutorial_02",
    lo=3,
    names=1,
    postcalc=1,
    roundts=1,
)

# %% [markdown]
# These few lines are everything that is needed to run a REMix model once the data is set up. For the evaluation of
# results head over to part c of this tutorial.
