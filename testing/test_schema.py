import pytest
from remix.framework.schema.parser import main
from remix.framework.schema.templates import sm
from pathlib import Path
import os, shutil
import platform
import jsonschema
import requests
import json
is_linux = platform.system() == "Linux"

LATEST = Path(__file__).parents[1] / "remix/framework/schema/json/latest"
LOCAL_PROFILE = Path(__file__).parents[1].joinpath("remix/framework/schema/json/table-schema.json")

def clean_metadata():
    metadata_exists = LATEST.exists()
    metadata_isempty = not any(LATEST.iterdir()) if metadata_exists else True
    if not metadata_isempty:
        for filename in os.listdir(LATEST):
            file_path = os.path.join(LATEST, filename)
            if os.path.isfile(file_path) or os.path.islink(file_path):
                os.unlink(file_path)
            elif os.path.isdir(file_path):
                shutil.rmtree(file_path)

class TestManager:
    def test_validate_schema_checker(self):
        if LOCAL_PROFILE.exists():
            if os.path.isfile(LOCAL_PROFILE) or os.path.islink(LOCAL_PROFILE):
                os.unlink(LOCAL_PROFILE)
            elif os.path.isdir(LOCAL_PROFILE):
                shutil.rmtree(LOCAL_PROFILE)
        sm.check_latest()

    def test_get_tabular_package_template(self):
        package_template = sm.get_tabular_package_template()
        for key in ["name", "profile", "resources"]:
            assert key in package_template.keys()

    def test_get_oem_metadata(self):
        metadata = sm.get_schemas_oem("latest")
        pass



@pytest.mark.skip(reason="Not implemented")
class TestTemplates:
    def test_default_dataframes(self):
        raise NotImplementedError

    def test_distribute_dictionary(self):
        raise NotImplementedError

    def test_empty_dataframe(self):
        raise NotImplementedError

    def test_empty_profile(self):
        raise NotImplementedError


class TestParser:
    def test_main(self):
        clean_metadata()
        main()
        METADATA_EXISTS = LATEST.exists()
        METADATA_ISEMPTY = not any(LATEST.iterdir()) if METADATA_EXISTS else True
        assert not METADATA_ISEMPTY
        

