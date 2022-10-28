"""REMix data schema manager"""
import json
import os
import re
from glob import glob
from pathlib import Path
from pathlib import PurePath

from remix.framework import __remixhome__
from remix.framework import __version__
from remix.framework import __versionhome__

LATEST = Path(__versionhome__).joinpath("schema").joinpath("json")
METADATA_EXISTS =  LATEST.exists()
METADATA_ISEMPTY = not any(LATEST.iterdir()) if METADATA_EXISTS else True

if (not METADATA_EXISTS) or METADATA_ISEMPTY:
    from remix.framework.schema.parser import main as parse
    parse()


class Manager:
    """REMix data schema manager"""

    def get_resources(self, version="latest"):
        available_versions = list(Path(__remixhome__).iterdir())
        available_versions = [s for s in available_versions if (bool(re.search(r"\d*\.\d*\.\d*", str(s)))) or (f"{__version__}" in str(s))]
        schema_dict = {PurePath(s).parts[-1]:s for s in available_versions}
        latest_version = LATEST.as_posix()

        if version == "latest":
            schema_paths = self.find_schema_paths(latest_version)
        else:
            if version in schema_dict:
                schema_paths = self.find_schema_paths(schema_dict[version])
            else:
                raise KeyError(f"Schemas version {version} is not valid")

        schemas = {
            PurePath(s).parts[-1].split(".")[0]: self.load_schema(s)
            for s in schema_paths
        }
        schemas["version"] = (
            version if version != "latest" else PurePath(latest_version).parts[-1]
        )
        return schemas

    def get_schemas(self, version="latest"):
        """Get as proper schemas."""
        resources = self.get_resources(version=version)
        schemas = {
            k: v["schema"] for k, v in resources.items() if k != "version"
        }
        return schemas

    def get_tabular_package_template(self, version="latest"):
        """Get the given schema as a dictionary."""
        resources = self.get_resources(version=version)
        resource_array = [
            v for k, v in resources.items() if k != "version"
        ]
        ver = resources["version"]
        package = {
            "name": f"REMix data v{ver}",
            "profile": "tabular-data-package",
            "resources": resource_array
            
        }
        return package

    @staticmethod
    def find_schema_paths(path):
        schema_paths = glob(os.path.join(path, "*.schema.json"))
        return schema_paths

    @staticmethod
    def load_schema(path):
        with open(os.path.join(path), "rb") as f:
            schema = json.loads(f.read())
        return schema

    @staticmethod
    def calculate_value(string):
        """Calculate value of the schema semantic version."""
        vals = [int(st) for st in string.split(".") if st != "latest"]
        return (
            vals[0] * 100 + vals[1] * 10 + vals[2] * 1 if string != "latest" else string
        )
