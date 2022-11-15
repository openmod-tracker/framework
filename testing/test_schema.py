import pytest
from remix.framework.schema.parser import main as parse
from remix.framework.schema.templates import sm
from pathlib import Path
import os, shutil
import platform
from remix.framework import __versionhome__, __remixhome__

is_linux = platform.system() == "Linux"
LATEST = Path(__versionhome__) / "schema/json"
LOCAL_PROFILE = Path(__remixhome__).joinpath("specifications").joinpath("table-schema.json")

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
    def test_main(self, metadata_cleaner):
        metadata_cleaner()
        LATEST = Path(__versionhome__) / "schema/json"
        parse()
        METADATA_EXISTS = LATEST.exists()
        METADATA_ISEMPTY = not any(LATEST.iterdir()) if METADATA_EXISTS else True
        assert not METADATA_ISEMPTY
        

