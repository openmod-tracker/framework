"""REMix data schema manager"""
import os
import re
from glob import glob
from pathlib import Path
from pathlib import PurePath

import yaml

LATEST = Path(__file__).parent.joinpath("schemas").joinpath("latest")
METADATA_EXISTS = LATEST.exists()
METADATA_ISEMPTY = not any(LATEST.iterdir()) if METADATA_EXISTS else True
if (not METADATA_EXISTS) or METADATA_ISEMPTY:
    from remix.framework.metadata.parser import main as parse

    parse()


class Manager:
    """REMix data schema manager"""

    def get_schemas(self, version="latest"):
        """Get schemas from the local storage."""
        available_versions = list(Path(__file__).parent.joinpath("schemas").iterdir())
        available_versions = [
            s
            for s in available_versions
            if (bool(re.search(r"\d*\.\d*\.\d*", str(s)))) or ("latest" in str(s))
        ]
        schema_dict = {PurePath(s).parts[-1]: s for s in available_versions}
        version_values = {self.calculate_value(k): v for k, v in schema_dict.items()}
        latest_version = version_values[max(version_values.keys())]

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

    def get_json_schema(self, version="latest"):
        """Get the given schema as a dictionary."""
        schemas = self.get_schemas(version=version)
        resources = [
            {"name": k, "schema": v} for k, v in schemas.items() if k != "version"
        ]
        ver = schemas["version"]
        json_schema = {
            "name": f"REMix data v{ver}",
            "resources": resources,
        }
        return json_schema

    @staticmethod
    def find_schema_paths(path):
        """Find schemas in the local storage path."""
        schema_paths = glob(os.path.join(path, "*.schema.yaml"))
        return schema_paths

    @staticmethod
    def load_schema(path):
        """Load the schema."""
        with open(os.path.join(path), "rb") as fil:
            schema = yaml.safe_load(fil.read())
        return schema

    @staticmethod
    def calculate_value(string):
        """Calculate value of the schema semantic version."""
        vals = [int(st) for st in string.split(".") if st != "latest"]
        return (
            vals[0] * 100 + vals[1] * 10 + vals[2] * 1 if string != "latest" else string
        )
