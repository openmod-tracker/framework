import os
import json
import urllib.parse

with open("docs/scripts/smv_versions.json") as f:
    svm_versions = json.load(f)

base_url = 'https://remix.pages.gitlab.dlr.de/framework/'
versions = [{'name': v, 'version': v, 'url': urllib.parse.quote(f"{base_url}{v}/")} for v in svm_versions]

os.makedirs("public/_static", exist_ok=True)
with open("public/_static/versions.json", 'w') as f:
    json.dump(versions, f, indent=2)
