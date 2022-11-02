import pytest
from remix.framework.backend.polars import PolarsDataset
from remix.framework.backend.excel import ExcelInstance
from remix.framework.api.instance import Instance
from pathlib import Path

EXAMPLE_DATA_PATH = Path(r"testing/instances/minimal_lp/data")
NAMED_MODEL_INSTANCE = Path(r"testing/input/named_csv_input")

@pytest.fixture
def example_dataframes():
    instance = Instance.from_path(path=EXAMPLE_DATA_PATH, inherit=True, index_names=True)
    dataframes = instance.dataframes
    return dataframes

@pytest.fixture
def temporal_excel_file(tmp_path, example_dataframes):
    excel_instance = ExcelInstance.from_dataframes(example_dataframes, workbook=f"{tmp_path}/example.xlsx")
    excel_instance.write(fileformat="xlsx")
    assert Path(f"{tmp_path}/example.xlsx").exists()
    return f"{tmp_path}/example.xlsx"
class TestPolarsBackend:
    def test_polars_csv_input(self, tmp_path):
        scenario = PolarsDataset.from_path(
            NAMED_MODEL_INSTANCE, parent_files=None, version="latest", name="base"
        )
        scenario.inherit()
        scenario.write(output_path=tmp_path)

class TestExcelBackend:
    def test_excel_input_output(self, temporal_excel_file, tmp_path):
        instance = ExcelInstance(workbook=temporal_excel_file, datadir=tmp_path)
        instance.write(fileformat="csv", infer=True)
        assert len(list(tmp_path.iterdir())) == 37

