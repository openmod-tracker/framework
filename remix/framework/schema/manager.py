"""REMix data schema manager"""
import os
import re
from glob import glob
from pathlib import Path
from pathlib import PurePath

import json
from typing import Union

LATEST = Path(__file__).parent.joinpath("json").joinpath("latest")
METADATA_EXISTS = LATEST.exists()
METADATA_ISEMPTY = not any(LATEST.iterdir()) if METADATA_EXISTS else True

if (not METADATA_EXISTS) or METADATA_ISEMPTY:
    from remix.framework.schema.parser import main as parse

    parse()


class Manager:
    """REMix data schema manager. This class has methods to get the schemas from their input files."""

    def get_resources(self, version: str = "latest") -> dict:
        """Get the model schemas as they are written by the parser. This includes keys that are not
        valid in the context of a tabular data schema but are necessary for a resource schema.

        Args:
            version (str, optional): Version of the model resource schemas. Defaults to "latest".

        Raises:
            KeyError: If a invalid version is given.

        Returns:
            dict: Dictionary with the resource schemas of the model.
        """
        available_versions = list(Path(__file__).parent.joinpath("json").iterdir())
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

    def get_schemas(self, version: str = "latest") -> dict:
        """Returns schemas valid in the context of a tabular data schema.

        Args:
            version (str, optional): ersion of the model schemas. Defaults to "latest".

        Returns:
            dict: Dictionary with the schemas of the model.
        """
        resources = self.get_resources(version=version)
        schemas = {k: v["schema"] for k, v in resources.items() if k != "version"}
        return schemas

    def get_tabular_package_template(self, version: str = "latest") -> dict:
        """Get the given schema version as a template for building tabular data packages."""
        resources = self.get_resources(version=version)
        resource_array = [v for k, v in resources.items() if k != "version"]
        ver = resources["version"]
        package = {
            "name": f"REMix data v{ver}",
            "profile": "tabular-data-package",
            "resources": resource_array,
        }
        return package

    @staticmethod
    def find_schema_paths(path: str) -> dict:
        """Helper method to find schemas in a given directory.

        Args:
            path (str): Path of the directory containing the schemas.

        Returns:
            list: List of the schemas contained in the given directory.
        """
        schema_paths = glob(os.path.join(path, "*.schema.json"))
        return schema_paths

    @staticmethod
    def load_schema(path) -> dict:
        """Helper method to load schemas from its path.

        Args:
            path (str): Path to the schema.

        Returns:
            dict: Dictionary with a single schema information.
        """
        with open(os.path.join(path), "rb") as f:
            schema = json.loads(f.read())
        return schema

    @staticmethod
    def calculate_value(string: str) -> Union[str, int]:
        """Calculate value of the schema semantic version."""
        vals = [int(st) for st in string.split(".") if st != "latest"]
        return (
            vals[0] * 100 + vals[1] * 10 + vals[2] * 1 if string != "latest" else string
        )
