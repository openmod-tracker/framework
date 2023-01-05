import os
import glob 
import json
import shutil

PUBLIC_DIRECTORY = "public"
VERSIONS_JSON = "public/_static/versions.json"

with open(VERSIONS_JSON, "r") as vj:
    versions = json.load(vj)
keep = [os.path.join(*(v["name"].split("/"))) for v in versions] + ["_static"]

all_folders = list(glob.glob(f"{PUBLIC_DIRECTORY}/*")) + list(glob.glob(f"{PUBLIC_DIRECTORY}/*/*"))
all_folders = [os.path.join(*(af.split(os.path.sep)[1:])) for af in all_folders if os.path.isdir(af)]

for f in all_folders:
    if all([f not in k for k in keep]):
        print(f"Removing {f}")
        shutil.rmtree(os.path.join(PUBLIC_DIRECTORY, f), ignore_errors=True)
    else:
        print(f"{f} was not removed")
