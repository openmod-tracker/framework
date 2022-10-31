from remix.framework.backend.polars import PolarsDataset
from remix.framework.backend.excel import ExcelInstance

class TestPolarsBackend:
    def test_polars_csv_input(self, tmp_path):
        scenario = PolarsDataset.from_path(
            "testing/input/named_csv_input/data", parent_files=None, version="latest", name="base"
        )
        scenario.inherit()
        scenario.write(output_path=tmp_path)

class TestExcelBackend:
    def test_excel_input(self, tmp_path):
        scenario = PolarsDataset.from_path(
            "testing/input/named_csv_input/data", parent_files=None, version="latest", name="base"
        )
        scenario.inherit()
        scenario.write(output_path=tmp_path)

    def test_excel_output(self, tmp_path):
        instance = ExcelInstance(workbook="example.xlsx", index_names=True, column_names=True)
        instance.write(fileformat="xlsx")

