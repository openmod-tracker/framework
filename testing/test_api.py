from pandas import DataFrame, MultiIndex
from pandas.testing import assert_frame_equal
import pytest
from remix.core.metadata.schemas import default_dataframes
from remix.core.api.dataset import ScenarioData
from pathlib import Path

#EXAMPLE_DATA_PATH = Path(r"testing/instances/minimal_lp/data")

@pytest.fixture
def example_dataframes():
    sets = {"set_converter_techs": ["tech_a", "tech_b"],
            "set_nodesdata": ["DE"],
            "set_years": ["2050"],
            "set_indicators": ["SystemCost"]}
    index = MultiIndex.from_product([["DE"], ["2050"], ["tech_a"]])
    accounting_indicatorbounds = DataFrame({"discount":[0.03], "endyear": [1], "obj": [1]}, 
                                            index=MultiIndex.from_product([["global"],["horizon"], ["SystemCost"]]))
    parameters = {"converter_capacityparam": DataFrame({"unitsLowerLimit": 0, "unitsUpperLimit": 1}, index=index),
                  "accounting_indicatorbounds": accounting_indicatorbounds}
    timeseries = {}
    maps = {}
    dataframes = {"sets": sets, "parameters": parameters,
                  "timeseries": timeseries, "maps": maps}
    return dataframes
class TestDataset:
    def test_dataframe_constructor(self, example_dataframes):
        scenario = ScenarioData.from_dataframes(example_dataframes)

        assert scenario.ready, "Something went wrong during the from dataframes construction"
        assert isinstance(scenario, ScenarioData), "Something went wrong during the from dataframes construction"

        assert scenario.set.converter_techs == ["tech_a", "tech_b"]
        assert scenario.set.nodesdata == ["DE"]
        assert scenario.set.years == ["2050"]
        assert scenario.set.indicators == ["SystemCost"]

        assert_frame_equal(scenario.parameter.accounting_indicatorbounds, example_dataframes["parameters"]["accounting_indicatorbounds"])
        assert_frame_equal(scenario.parameter.converter_capacityparam, example_dataframes["parameters"]["converter_capacityparam"])

    def test_default_dataframes(self):
        scenario = ScenarioData.init()

        assert scenario.ready, "Something went wrong during the init construction"
        assert isinstance(scenario, ScenarioData), "Something went wrong during the init construction"

    def test_wrong_dataframes(self):
        defaults_shallow = default_dataframes(flat=True)
        wrong_dataframes = defaults_shallow.copy()
        wrong_dataframes["wrong_name"] = DataFrame()
        with pytest.raises(KeyError) as e_info:
            scenario = ScenarioData.from_dataframes(wrong_dataframes) 


    def test_flat_dataframes(self, example_dataframes):
        only_values = [v for v in example_dataframes.values()]
        flat_input = {}
        for vals in only_values:
            flat_input.update(vals)
        scenario = ScenarioData.from_dataframes(flat_input)
        assert scenario.ready, "Something went wrong during the from dataframes construction"


    # def test_path_constructor(self):
    #     scenario = ScenarioData.from_path(EXAMPLE_DATA_PATH, parent_files=None, version="latest", name="base")
    #     assert scenario.ready, "Something went wrong during the from path construction"

    #     assert "DE" in scenario.set.nodesdata
    #     assert scenario.set.years == ["2020"]


    # def test_get_dataframes(self):
    #     scenario = ScenarioData.from_path(EXAMPLE_DATA_PATH, parent_files=None, version="latest", name="base")

    #     dataframes = scenario.get_dataframes()

    #     assert "sets" in dataframes.keys()
    #     assert "parameters" in dataframes.keys()
    #     assert "timeseries" in dataframes.keys()
    #     assert "maps" in dataframes.keys()

    # def test_export(self, tmp_path):
    #     scenario = ScenarioData.from_path(EXAMPLE_DATA_PATH, parent_files=None, version="latest", name="base")
    #     tp = tmp_path / "data"
    #     tp.mkdir()
    #     scenario.inherit(tp, buffer=False, format="csv")
    #     assert len(list(tp.iterdir())) == 39

class TestRun:
    pass