import pytest
from remix.framework.schema.parser import main
from pathlib import Path
import os, shutil
import platform

is_linux = platform.system() == "Linux"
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
        LATEST = Path(__file__).parents[1] / "remix/framework/metadata/schemas/latest"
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

