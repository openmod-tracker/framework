import pytest
from remix.framework.schema.parser import main
from remix.framework.schema.templates import sm
from pathlib import Path
import os, shutil
import platform
import jsonschema
import requests
import json
from remix.framework import __versionhome__
is_linux = platform.system() == "Linux"

@pytest.fixture
def table_schema():
    PROFILE = "https://specs.frictionlessdata.io/schemas/table-schema.json"
    response = requests.get(PROFILE).json()
    return response

@pytest.mark.skip(reason="Not implemented")
class TestManager:
    def test_get_schemas(self):
        raise NotImplementedError

    def test_get_json_schema(self):
        raise NotImplementedError

    def test_find_schema_paths(self):
        raise NotImplementedError

    def test_load_schema(self):
        raise NotImplementedError

    def test_calculate_value(self):
        raise NotImplementedError


@pytest.mark.skip(reason="Not implemented")
class TestSchemas:
    def test_default_dataframes(self):
        raise NotImplementedError

    def test_distribute_dictionary(self):
        raise NotImplementedError

    def test_empty_dataframe(self):
        raise NotImplementedError

    def test_empty_profile(self):
        raise NotImplementedError


class TestParser:
    @pytest.mark.skipif(is_linux, reason="Currently not working on the ENTU")
    def test_main(self):
        LATEST = Path(__versionhome__) / "schema/json"
        METADATA_EXISTS = LATEST.exists()
        METADATA_ISEMPTY = not any(LATEST.iterdir()) if METADATA_EXISTS else True
        
        if not METADATA_ISEMPTY:
            for filename in os.listdir(LATEST):
                file_path = os.path.join(LATEST, filename)
                if os.path.isfile(file_path) or os.path.islink(file_path):
                    os.unlink(file_path)
                elif os.path.isdir(file_path):
                    shutil.rmtree(file_path)
        
        main()
        METADATA_ISEMPTY = not any(LATEST.iterdir()) if METADATA_EXISTS else True

        assert not METADATA_ISEMPTY

    def test_validate_schemas(self,table_schema):
        schemas = sm.get_schemas()
        validator = jsonschema.Draft4Validator(table_schema)
        for schema in schemas:
            try:
                validator.validate(schema)
            except jsonschema.ValidationError:
                for e in validator.iter_errors(schema):
                    print(e)
                raise jsonschema.ValidationError

    def test_get_tabular_package_template(self):
        package_template = sm.get_tabular_package_template()
        
        for key in ["name", "profile", "resources"]:
            assert key in package_template.keys()

        

