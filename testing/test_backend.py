from rich import inspect
from remix.framework.backend.polars import PolarsDataset
from remix.framework.backend.excel import ExcelInstance
from pathlib import Path

EXAMPLE_DATA_PATH = Path(r"testing/instances/minimal_lp/data")
class TestPolarsBackend:
    def test_polars_csv_input(self, tmp_path):
        scenario = PolarsDataset.from_path(
            EXAMPLE_DATA_PATH, parent_files=None, version="latest", name="base"
        )
        scenario.inherit()
        scenario.write(output_path=tmp_path)

class TestExcelBackend:
    def test_excel_input(self, tmp_path):
        pass

    def test_excel_output(self, tmp_path, ):
        scenario_example = ExcelInstance.from_path(
            EXAMPLE_DATA_PATH, inherit=True
        )
        dataframes = scenario_example.dataframes
        instance = ExcelInstance.from_dataframes(dataframes=dataframes, workbook="example.xlsx", index_names=True, column_names=True)
        instance.write(fileformat="xlsx")

