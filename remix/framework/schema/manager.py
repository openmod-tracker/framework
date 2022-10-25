"""REMix data schema manager"""
import json
import logging
import os
import re
from glob import glob
from pathlib import Path
from pathlib import PurePath

import jsonschema
import requests

from remix.framework.schema.parser import main as parse

LATEST = Path(__file__).parent.joinpath("json").joinpath("latest")
METADATA_EXISTS = LATEST.exists()
METADATA_ISEMPTY = not any(LATEST.iterdir()) if METADATA_EXISTS else True
LOCAL_PROFILE = Path(__file__).parent.joinpath("json").joinpath("table-schema.json")
PROFILE = "https://specs.frictionlessdata.io/schemas/table-schema.json"


class Manager:
    """REMix data schema manager"""

    def __init__(self):
        # Check schema consistency by init
        self.check_latest()

    def check_latest(self):
        if (not METADATA_EXISTS) or METADATA_ISEMPTY:
            parse()
        # validate
        if METADATA_EXISTS:
            if not LOCAL_PROFILE.exists():
                response = requests.get(PROFILE)
                if response.status_code == 200:
                    validation_profile = response.json()
                    with open(LOCAL_PROFILE, "w") as fp:
                        json.dump(validation_profile, fp)
                else:
                    logging.INFO(
                        "The metadata profile could not be downloaded, skipping validation"
                    )
                    return
            else:
                with open(LOCAL_PROFILE, "r") as fp:
                    validation_profile = json.load(fp)
            validator_class = jsonschema.validators.validator_for(validation_profile)
            validator = validator_class(validation_profile)
            try:
                schemas = self.get_schemas("latest")
            except KeyError:
                logging.INFO(
                    "The local schemas are invalid, deleting and downloading again"
                )
                parse()
            errors = {}
            for schema in schemas:
                try:
                    validator.validate(schema)
                except jsonschema.ValidationError:
                    errors[schema] = []
                    for e in validator.iter_errors(schema):
                        errors[schema].append(e)
            if len(errors.keys()) != 0:
                wrong_schemas = list(errors.keys())
                raise jsonschema.ValidationError(
                    f"There was errors in: {wrong_schemas}"
                )

    def get_resources(self, version="latest"):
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

    def get_schemas(self, version="latest"):
        """Get as proper schemas."""
        resources = self.get_resources(version=version)
        schemas = {k: v["schema"] for k, v in resources.items() if k != "version"}
        return schemas

    def get_schemas_oem(self, version="latest"):
        """Schemas compatible with the Open Energy Metadata"""
        # FIXME: Do we really need this? OMI handles extra fields...
        # FIXME: Return schemas or resources?
        resources = self.get_resources(version=version)
        schemas = {k: v["schema"] for k, v in resources.items() if k != "version"}
        out_schemas = []
        for sc in schemas.values():
            new_fields = []
            sorting_index = {f["name"]: i for i, f in enumerate(sc["fields"])}
            for field in sc["fields"]:
                # Remove non compatible properties.
                current_field = {}
                for k, v in field.items():
                    if k in ["name", "description", "type", "isAbout", "valueReference"]:
                        current_field[k] = v
                new_fields.append(current_field)
            new_fields.sort(key=lambda x: sorting_index[x["name"]])
            sc["fields"] = new_fields
            out_schemas.append(sc)
        return out_schemas

    def get_tabular_package_template(self, version="latest"):
        """Get the given schema as a dictionary."""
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
