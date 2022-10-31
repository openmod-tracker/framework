import pytest
from remix.framework.backend.polars import PolarsDataset
from remix.framework.backend.excel import ExcelInstance
from pathlib import Path

EXAMPLE_DATA_PATH = Path(r"testing/instances/minimal_lp/data")

@pytest.fixture
def temporal_excel_file(tmp_path):
    instance = ExcelInstance.from_path(path=EXAMPLE_DATA_PATH, workbook=f"{tmp_path}/example.xlsx", inherit=True)
    instance.write(fileformat="xlsx")
    assert Path(f"{tmp_path}/example.xlsx").exists()
    return tmp_path
class TestPolarsBackend:
    def test_polars_csv_input(self, tmp_path):
        scenario = PolarsDataset.from_path(
            EXAMPLE_DATA_PATH, parent_files=None, version="latest", name="base"
        )
        scenario.inherit()
        scenario.write(output_path=tmp_path)

class TestExcelBackend:
    def test_excel_input(self, temporal_excel_file):
        instance = ExcelInstance(workbook=temporal_excel_file)
        pass

