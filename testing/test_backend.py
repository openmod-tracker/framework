from remix.framework.backend.polars import PolarsDataset

class TestPolarsBackend:
    def test_polars_csv_input(self, tmp_path):
        scenario = PolarsDataset.from_path(
            "testing/input/named_csv_input/data", parent_files=None, version="latest", name="base"
        )
        scenario.inherit()
        scenario.write(output_path=tmp_path)
