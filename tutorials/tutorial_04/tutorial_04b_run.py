# %% [markdown]
# # Tutorial 4 - Part b: running the model
#
# For further explanations on what happens in this part of the model execution, refer to `tutorial_01b_run.py`.
# %%
# loading model built in `tutorial_04a_build.py`
from tutorial_04a_build import m

# %%
# write all *.dat files to `tutorial_04/data/` directory
m.write(fileformat="dat")

# running GAMS from Python script
m.run(
    resultfile="tutorial_04",
    lo=3,
    names=1,
    postcalc=1,
    roundts=1,
)
# %% [markdown]
# These few lines are everything that is needed to run a REMix model once the data is set up. For the evaluation of
# results head over to part c of this tutorial.
