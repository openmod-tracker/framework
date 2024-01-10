import os
import json
import urllib.parse
import sys

with open("docs/scripts/smv_versions.json") as f:
    svm_versions = json.load(f)

# Define the base_url for our version switcher.
if (len(sys.argv) > 1) and (sys.argv[1] == "internal"):
    base_url = 'https://remix.pages.gitlab.dlr.de/framework/'
else:
    base_url = 'https://dlr-ve.gitlab.io/esy/remix/framework/'

versions = [{'name': v, 'version': v, 'url': f"{base_url}{urllib.parse.quote(v)}/"} for v in svm_versions]

os.makedirs("public/_static", exist_ok=True)
with open("public/_static/versions.json", 'w') as f:
    json.dump(versions, f, indent=2)
