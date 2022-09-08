from pandas import DataFrame, MultiIndex
from pandas.testing import assert_frame_equal
import pytest
from remix.framework.metadata.schemas import default_dataframes
from remix.framework.api.dataset import ScenarioData
from pathlib import Path
from remix.framework.tools.utilities import to_dat, build_timeseries_range
from copy import deepcopy
EXAMPLE_DATA_PATH = Path(r"testing/instances/minimal_lp/data")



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
    converter_activityprofile = DataFrame(columns = build_timeseries_range(), index = MultiIndex.from_product([["DE"], ["2050"], ["tech_a"], ["upper"]])).fillna(0)
    timeseries = {"converter_activityprofile": converter_activityprofile}
    map_aggregatenodesmodel = DataFrame(index=MultiIndex.from_tuples([("DE", "DE")]))
    maps = {"map_aggregatenodesmodel": map_aggregatenodesmodel}
    dataframes = {"sets": sets, "parameters": parameters,
                  "timeseries": timeseries, "maps": maps}
    return dataframes

@pytest.fixture
def temporary_dat_files(tmp_path_factory, example_dataframes):
    temporary_dat_files = tmp_path_factory.mktemp("tmp")
    dfs = deepcopy(example_dataframes)
    scen = ScenarioData.from_dataframes(dfs)
    scen.write(temporary_dat_files, format="dat")
    return temporary_dat_files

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


    def test_path_constructor(self):
        scenario = ScenarioData.from_path(EXAMPLE_DATA_PATH, parent_files=None, version="latest", name="base")
        scenario.inherit()
        assert scenario.ready, "Something went wrong during the from path construction"

        assert "DE" in scenario.set.nodesdata
        assert scenario.set.years == ["2020"]


    def test_get_dataframes(self):
        scenario = ScenarioData.from_path(EXAMPLE_DATA_PATH, parent_files=None, version="latest", name="base")
        dataframes = scenario.get_dataframes()

        assert "sets" in dataframes
        assert "parameters" in dataframes
        assert "timeseries" in dataframes
        assert "maps" in dataframes

    def test_write(self, tmp_path):
        scenario = ScenarioData.from_path(EXAMPLE_DATA_PATH, parent_files=None, version="latest", name="base")
        tp = tmp_path / "data"
        tp.mkdir()
        scenario.write(tp, inspect=False, format="dat")
        assert len(list(tp.iterdir())) == 38

    def test_scenario_find_files(self, temporary_dat_files):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen._find_files()
        file_names = [Path(f).name for f in scen.files]
        assert set(file_names) == {'accounting_indicatorbounds.dat', 'converter_capacityparam.dat', 'set_converter_techs.dat', 
                              'set_indicators.dat', 'set_nodesdata.dat', 'set_years.dat', 'accounting_indicatorbounds.dat',
                              'converter_capacityparam.dat', 'set_converter_techs.dat', 'set_indicators.dat', 'set_nodesdata.dat', 
                              'set_years.dat'}, "The files found in the scenario do not match."

    def test_scenario_arrange_files(self, temporary_dat_files):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen._arrange_files()
        scen.arranged_files
        assert all([len(v) == 1 for v in scen.arranged_files.values()]), "There was unexpected duplicates in arranged files."

    def test_split_parameters_sets(self, temporary_dat_files):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen._arrange_files()       
        scen._split_parameters_sets()
        assert all([len(v) == 1 for v in scen.parameters.values()]), "There was unexpected duplicates in parameter files."
        assert all([len(v) == 1 for v in scen.sets.values()]), "There was unexpected duplicates in set files."
        assert all([len(v) == 1 for v in scen.timeseries.values()]), "There was unexpected duplicates in timeseries files."
        assert all([len(v) == 1 for v in scen.maps.values()]), "There was unexpected duplicates in maps files."

    def test_search_duplicates_raise(self, temporary_dat_files):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen._arrange_files()       
        scen._split_parameters_sets()
        # Adding some duplicate
        scen.files.append(scen.parameters["converter_capacityparam.dat"][0].replace("converter_capacityparam", "converter_capacityParam"))
        with pytest.raises(RuntimeError) as exc_info: 
            scen._search_duplicates()      
        assert exc_info.value.args[0] == "Duplicate files found in the input", "The duplicate file error was not raised properly"

    def test_search_duplicates_pass(self, temporary_dat_files):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen._arrange_files()       
        scen._split_parameters_sets()
class TestRun:
    pass