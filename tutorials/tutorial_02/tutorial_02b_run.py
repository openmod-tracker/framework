# %% [markdown]
# # Tutorial 2 - Part b: running the model
#
# For further explanations on what happens in this part of the model execution, refer to `tutorial_01b_run.py`.
# %%
# loading model built in `tutorial_02a_build.py`
from remix.framework.api.instance import Instance
import pathlib as pt

_path_tut2_data = pt.Path("../tutorial_02/data")

if not _path_tut2_data.exists():
    raise IOError("You need to run tutorial 2a first!")

m = Instance.from_path(_path_tut2_data)
m.datadir = _path_tut2_data
# %%
# running GAMS from Python script
m.run(
    resultfile="tutorial_02",
    lo=3,
    names=1,
    postcalc=1,
    roundts=1,
)
# %% [markdown]
# These few lines are everything that is needed to run a REMix model once the data is set up. For the evaluation of
# results head over to part c of this tutorial.
