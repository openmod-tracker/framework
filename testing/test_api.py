from pandas import DataFrame, MultiIndex
from pandas.testing import assert_frame_equal
import pytest
from remix.framework.metadata.schemas import default_dataframes
from remix.framework.api.dataset import ScenarioData, DataPackage, container_factory
from pathlib import Path
from remix.framework.tools.utilities import build_timeseries_range, read_csv
from copy import deepcopy
from remix.framework.api.run import run_remix
from remix.framework.api.instance import Instance
EXAMPLE_DATA_PATH = Path(r"testing/instances/minimal_lp/data")


@pytest.fixture
def example_dataframes():
    sets = {
        "set_converter_techs": ["tech_a", "tech_b"],
        "set_nodesdata": ["DE"],
        "set_years": ["2050"],
        "set_indicators": ["SystemCost"],
    }
    index = MultiIndex.from_product([["DE"], ["2050"], ["tech_a"]])
    accounting_indicatorbounds = DataFrame(
        {"discount": [0.03], "endyear": [1], "obj": [1]},
        index=MultiIndex.from_product([["global"], ["horizon"], ["SystemCost"]]),
    )
    parameters = {
        "converter_capacityparam": DataFrame(
            {"unitsLowerLimit": 0, "unitsUpperLimit": 1}, index=index
        ),
        "accounting_indicatorbounds": accounting_indicatorbounds,
    }
    converter_activityprofile = DataFrame(
        columns=build_timeseries_range(),
        index=MultiIndex.from_product([["DE"], ["2050"], ["tech_a"], ["upper"]]),
    ).fillna(0)
    timeseries = {"converter_activityprofile": converter_activityprofile}
    map_aggregatenodesmodel = DataFrame(index=MultiIndex.from_tuples([("DE", "DE")]))
    maps = {"map_aggregatenodesmodel": map_aggregatenodesmodel}
    dataframes = {
        "sets": sets,
        "parameters": parameters,
        "timeseries": timeseries,
        "maps": maps,
    }
    return dataframes


@pytest.fixture
def example_dataframes_distancetypes(example_dataframes):
    transport_coefperdistance = DataFrame(
        columns=["coefPerDistance"],
        index=MultiIndex.from_product([["tech_a"], ["2050"], ["commodity_a"], ["sea", "land"]]),
    ).fillna(0)
    example_dataframes["parameters"]["transport_coefperdistance"] = transport_coefperdistance
    
    return example_dataframes

@pytest.fixture
def example_multiscenario_datfiles(tmp_path_factory, example_dataframes):

    dfs = deepcopy(example_dataframes)
    scen = ScenarioData.from_dataframes(dfs)
    temporary_sub_dat_files = tmp_path_factory.mktemp("tmp")
    scen.write(temporary_sub_dat_files, fileformat="dat")

    sets = example_dataframes["sets"]
    set_nodesdata = deepcopy(sets["set_nodesdata"])
    set_nodesdata.extend(["FR", "IT"])
    subscenario = {
        "sets": {
            "set_nodesdata": set_nodesdata,
        },
        "parameters": {},
        "maps": {},
        "timeseries": {},
    }
    scen_sub = ScenarioData.from_dataframes(subscenario)
    sub = temporary_sub_dat_files / "sub"
    sub.mkdir()
    scen_sub.write(sub, fileformat="dat")
    return temporary_sub_dat_files


@pytest.fixture
def example_three_level_multiscenario(tmp_path_factory, example_dataframes):

    dfs = deepcopy(example_dataframes)
    scen = ScenarioData.from_dataframes(dfs)
    temporary_sub_dat_files = tmp_path_factory.mktemp("tmp")
    scen.write(temporary_sub_dat_files, fileformat="dat")

    sets = example_dataframes["sets"]
    set_nodesdata = deepcopy(sets["set_nodesdata"])
    set_nodesdata.extend(["FR", "IT"])
    subscenario = {
        "sets": {
            "set_nodesdata": set_nodesdata,
        },
        "parameters": {},
        "maps": {},
        "timeseries": {},
    }
    scen_sub = ScenarioData.from_dataframes(subscenario)
    sub = temporary_sub_dat_files / "sub"
    sub.mkdir()
    scen_sub.write(sub, fileformat="dat")

    set_nodesdata.extend(["ES"])
    subscenario = {
        "sets": {
            "set_nodesdata": set_nodesdata,
        },
        "parameters": {},
        "maps": {},
        "timeseries": {},
    }
    scen_sub_sub = ScenarioData.from_dataframes(subscenario)
    sub_sub = temporary_sub_dat_files / "sub" / "sub"
    sub_sub.mkdir()
    scen_sub_sub.write(sub_sub, fileformat="dat")
    return temporary_sub_dat_files


@pytest.fixture
def example_multiscenario_csvfiles(tmp_path_factory, example_dataframes):

    dfs = deepcopy(example_dataframes)
    scen = ScenarioData.from_dataframes(dfs)
    temporary_sub_dat_files = tmp_path_factory.mktemp("tmp")
    scen.write(temporary_sub_dat_files, fileformat="csv")

    sets = example_dataframes["sets"]
    set_nodesdata = deepcopy(sets["set_nodesdata"])
    set_nodesdata.extend(["FR", "IT"])
    subscenario = {
        "sets": {
            "set_nodesdata": set_nodesdata,
        },
        "parameters": {},
        "maps": {},
        "timeseries": {},
    }
    scen_sub = ScenarioData.from_dataframes(subscenario)
    sub = temporary_sub_dat_files / "sub"
    sub.mkdir()
    scen_sub.write(sub, fileformat="csv")
    return temporary_sub_dat_files


@pytest.fixture
def temporary_dat_files(tmp_path_factory, example_dataframes):
    temporary_dat_files = tmp_path_factory.mktemp("tmp")
    dfs = deepcopy(example_dataframes)
    scen = ScenarioData.from_dataframes(dfs)
    scen.write(temporary_dat_files, fileformat="dat")
    return temporary_dat_files

@pytest.fixture
def temporary_csv_files(tmp_path_factory, example_dataframes):
    temporary_csv_files = tmp_path_factory.mktemp("tmp")
    dfs = deepcopy(example_dataframes)
    scen = ScenarioData.from_dataframes(dfs)
    scen.write(temporary_csv_files, fileformat="csv")
    return temporary_csv_files

class TestDataset:
    def test_dataframe_constructor(self, example_dataframes):
        scenario = ScenarioData.from_dataframes(example_dataframes)

        assert (
            scenario.ready
        ), "Something went wrong during the from dataframes construction"
        assert isinstance(
            scenario, ScenarioData
        ), "Something went wrong during the from dataframes construction"

        assert scenario.set.converter_techs == ["tech_a", "tech_b"]
        assert scenario.set.nodesdata == ["DE"]
        assert scenario.set.years == ["2050"]
        assert scenario.set.indicators == ["SystemCost"]

        assert_frame_equal(
            scenario.parameter.accounting_indicatorbounds,
            example_dataframes["parameters"]["accounting_indicatorbounds"],
        )
        assert_frame_equal(
            scenario.parameter.converter_capacityparam,
            example_dataframes["parameters"]["converter_capacityparam"],
        )

    def test_default_dataframes(self):
        scenario = ScenarioData.from_template()

        assert scenario.ready, "Something went wrong during the init construction"
        assert isinstance(
            scenario, ScenarioData
        ), "Something went wrong during the init construction"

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
        assert (
            scenario.ready
        ), "Something went wrong during the from dataframes construction"

    def test_path_constructor(self):
        scenario = ScenarioData.from_path(
            EXAMPLE_DATA_PATH, parent_files=None, version="latest", name="base"
        )
        scenario.inherit()
        assert scenario.ready, "Something went wrong during the from path construction"

        assert "DE" in scenario.set.nodesdata
        assert scenario.set.years == ["2020"]

    def test_get_dataframes(self):
        scenario = ScenarioData.from_path(
            EXAMPLE_DATA_PATH, parent_files=None, version="latest", name="base"
        )
        dataframes = scenario.get_dataframes()

        assert "sets" in dataframes
        assert "parameters" in dataframes
        assert "timeseries" in dataframes
        assert "maps" in dataframes

    def test_write(self, tmp_path):
        scenario = ScenarioData.from_path(
            EXAMPLE_DATA_PATH, parent_files=None, version="latest", name="base"
        )
        scenario.inherit()
        tp = tmp_path / "data"
        tp.mkdir()
        scenario.write(tp, inspect=False, fileformat="dat")
        assert len(list(tp.iterdir())) == 38

    def test_scenario_find_files(self, temporary_dat_files):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen._find_files()
        file_names = [Path(f).name for f in scen.files]
        assert set(file_names) == {
            "set_years.dat",
            "map_aggregatenodesmodel.dat",
            "set_nodesdata.dat",
            "set_converter_techs.dat",
            "accounting_indicatorbounds.dat",
            "converter_capacityparam.dat",
            "set_indicators.dat",
            "converter_activityprofile.dat",
        }, "The files found in the scenario do not match."

    def test_scenario_arrange_files(self, temporary_dat_files):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen._arrange_files()
        scen.arranged_files
        assert all(
            [len(v) == 1 for v in scen.arranged_files.values()]
        ), "There was unexpected duplicates in arranged files."

    def test_split_parameters_sets(self, temporary_dat_files):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen._arrange_files()
        scen._split_parameters_sets()
        assert all(
            [len(v) == 1 for v in scen.parameters.values()]
        ), "There was unexpected duplicates in parameter files."
        assert all(
            [len(v) == 1 for v in scen.sets.values()]
        ), "There was unexpected duplicates in set files."
        assert all(
            [len(v) == 1 for v in scen.timeseries.values()]
        ), "There was unexpected duplicates in timeseries files."
        assert all(
            [len(v) == 1 for v in scen.maps.values()]
        ), "There was unexpected duplicates in maps files."

    def test_search_duplicates_raise(self, temporary_dat_files):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen._arrange_files()
        scen._split_parameters_sets()
        # Adding some duplicate
        scen.files.append(
            scen.parameters["converter_capacityparam.dat"][0].replace(
                "converter_capacityparam", "converter_capacityParam"
            )
        )
        with pytest.raises(RuntimeError) as exc_info:
            scen._search_duplicates()
        assert (
            exc_info.value.args[0] == "Duplicate files found in the input"
        ), "The duplicate file error was not raised properly"

    def test_search_duplicates_pass(self, temporary_dat_files):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen._arrange_files()
        scen._split_parameters_sets()

    def test_inherit_dataframes(self, temporary_dat_files, example_dataframes):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen._arrange_files()
        scen._split_parameters_sets()
        scen._inherit_dataframes()
        assert (
            scen.dataframes.keys() == example_dataframes.keys()
        ), "The produced dataframe keys don't match"
        for k, v in scen.dataframes.items():
            assert (
                v.keys() == example_dataframes[k].keys()
            ), f"The contents of {k} don't match"
            for subk, subv in v.items():
                if isinstance(subv, list):
                    assert set(subv) == set(example_dataframes[k][subk])
                elif isinstance(subv, DataFrame):
                    assert set(subv.columns) == set(example_dataframes[k][subk].columns)

    def test_inherit_dataframes_csv(self, temporary_csv_files, example_dataframes):
        scen = ScenarioData.from_path(temporary_csv_files)
        scen._arrange_files()
        scen._split_parameters_sets()
        scen._inherit_dataframes()
        assert (
            scen.dataframes.keys() == example_dataframes.keys()
        ), "The produced dataframe keys don't match"
        for k, v in scen.dataframes.items():
            assert (
                v.keys() == example_dataframes[k].keys()
            ), f"The contents of {k} don't match"
            for subk, subv in v.items():
                if isinstance(subv, list):
                    assert set(subv) == set(example_dataframes[k][subk])
                elif isinstance(subv, DataFrame):
                    assert set(subv.columns) == set(example_dataframes[k][subk].columns)

    def test_assign_attributes_descriptor(
        self, temporary_dat_files, example_dataframes
    ):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen._arrange_files()
        scen._split_parameters_sets()
        scen._inherit_dataframes()
        scen.assign_attributes()

        assert (
            scen.set.converter_techs
            == example_dataframes["sets"]["set_converter_techs"]
        )
        assert scen.set.nodesdata == example_dataframes["sets"]["set_nodesdata"]
        assert scen.set.years == example_dataframes["sets"]["set_years"]
        assert scen.set.indicators == example_dataframes["sets"]["set_indicators"]

        assert (
            scen.parameter.converter_capacityparam["unitsLowerLimit"][0]
            == example_dataframes["parameters"]["converter_capacityparam"][
                "unitsLowerLimit"
            ][0]
        )
        assert (
            scen.parameter.accounting_indicatorbounds["discount"][0]
            == example_dataframes["parameters"]["accounting_indicatorbounds"][
                "discount"
            ][0]
        )

    def test_assign_attributes_roundtrip(self, temporary_dat_files):
        scen = ScenarioData.from_path(temporary_dat_files)
        scen.inherit()

        scen.set.nodesdata.append("FR")

        dfs = scen.get_dataframes()

        assert set(dfs["sets"]["set_nodesdata"]) == set(["DE", "FR"])

        dfs["sets"]["set_nodesdata"].append("ES")

        scen.assign_attributes(dfs)

        assert set(scen.set.nodesdata) == {"DE", "FR", "ES"}

    def test_write_csv_roundtrip(self, tmp_path):
        scenario = ScenarioData.from_path(
            EXAMPLE_DATA_PATH, parent_files=None, version="latest", name="base"
        )
        scenario.inherit()
        tp = tmp_path / "data"
        tp.mkdir()
        scenario.write(tp, inspect=False, fileformat="csv")
        assert len(list(tp.iterdir())) == 38

        scenario_csv = ScenarioData.from_path(
            tp, parent_files=None, version="latest", name="base"
        )
        scenario_csv.inherit()

        assert set(scenario.map.aggregatenodesmodel.index) == set(
            scenario_csv.map.aggregatenodesmodel.index
        )

        assert set(scenario.set.nodesdata) == set(scenario_csv.set.nodesdata)

        assert set(scenario.parameter.accounting_indicatorbounds.index) == set(
            scenario_csv.parameter.accounting_indicatorbounds.index
        )
        assert set(scenario.parameter.accounting_indicatorbounds.columns) == set(
            scenario_csv.parameter.accounting_indicatorbounds.columns
        )

        assert set(scenario.profile.converter_activityprofile.index) == set(
            scenario_csv.profile.converter_activityprofile.index
        )
        assert set(scenario.profile.converter_activityprofile.columns) == set(
            scenario_csv.profile.converter_activityprofile.columns
        )

    def test_write_csv_from_list(self, tmp_path, temporary_dat_files):
        scenario = ScenarioData.from_path(
            temporary_dat_files, parent_files=None, version="latest", name="base"
        )
        scenario.inherit()
        tp = tmp_path / "data"
        tp.mkdir()
        index = MultiIndex.from_product([["FR"], ["2050"], ["tech_a"]])
        old_param = scenario.parameter.converter_capacityparam
        new_param = [
            old_param,
            DataFrame({"unitsLowerLimit": 0, "unitsUpperLimit": 1}, index=index),
        ]
        scenario.parameter.converter_capacityparam = new_param

        old_map = scenario.map.aggregatenodesmodel
        new_map = [old_map, DataFrame(index=MultiIndex.from_tuples([("FR", "FR")]))]
        scenario.map.aggregatenodesmodel = new_map

        scenario.write(tp, inspect=False, fileformat="csv")
        assert len(list(tp.iterdir())) == 8
        converter_capacityparam = read_csv(f"{tp}/converter_capacityparam.csv")
        map_aggregatenodesmodel = read_csv(f"{tp}/map_aggregatenodesmodel.csv")

        assert tuple(converter_capacityparam.index) == (
            ("DE", "2050", "tech_a"),
            ("FR", "2050", "tech_a"),
        ), "The parameters were not built correctly"
        assert tuple(map_aggregatenodesmodel.index) == (
            ("DE", "DE"),
            ("FR", "FR"),
        ), "The maps were not built correctly"

    def test_multiscenario_dat_package(self, example_multiscenario_datfiles, tmp_path):
        dp = DataPackage(example_multiscenario_datfiles)
        base_path = tmp_path / "base"
        base_path.mkdir()
        sub_path = tmp_path / "sub"
        sub_path.mkdir()
        dp.inherit_scenario("base", base_path, fileformat="dat")
        dp.inherit_scenario("sub", sub_path, fileformat="dat")

        assert len(list(sub_path.iterdir())) == 8
        assert len(list(sub_path.iterdir())) == 8

        with open(sub_path / "set_nodesdata.dat", "r") as subset:
            data = subset.read()
            sets = data.strip().split("\n")

        assert set(sets) == {"DE", "FR", "IT"}

    def test_threescenario_dat_package(
        self, example_three_level_multiscenario, tmp_path
    ):
        dp = DataPackage(example_three_level_multiscenario)
        base_path = tmp_path / "base"
        base_path.mkdir()
        sub_path = tmp_path / "sub"
        sub_path.mkdir()
        sub_sub_path = tmp_path / "sub_sub"
        sub_sub_path.mkdir()

        dp.inherit_scenario("base", base_path, fileformat="dat")
        dp.inherit_scenario("sub", sub_path, fileformat="dat")
        dp.inherit_scenario("sub/sub", sub_sub_path, fileformat="dat")

        assert len(list(sub_path.iterdir())) == 8
        assert len(list(sub_path.iterdir())) == 8
        assert len(list(sub_sub_path.iterdir())) == 8

        with open(sub_path / "set_nodesdata.dat", "r") as subset:
            data = subset.read()
            sets = data.strip().split("\n")

        assert set(sets) == {"DE", "FR", "IT"}

        with open(sub_sub_path / "set_nodesdata.dat", "r") as subset:
            data = subset.read()
            sets = data.strip().split("\n")

        assert set(sets) == {"DE", "FR", "IT", "ES"}

    def test_inherit_all_package(self,  example_three_level_multiscenario, tmp_path):
        dp = DataPackage(example_three_level_multiscenario)
        dp.inherit_all(tmp_path)

        assert len(list(tmp_path.iterdir())) == 3
        for sub_dir in tmp_path.iterdir():
            assert len(list(Path(sub_dir).iterdir())) == 8

    def test_multiscenario_csv_package(self, example_multiscenario_csvfiles, tmp_path):
        dp = DataPackage(example_multiscenario_csvfiles)
        base_path = tmp_path / "base"
        base_path.mkdir()
        sub_path = tmp_path / "sub"
        sub_path.mkdir()
        dp.inherit_scenario("base", base_path, fileformat="dat")
        dp.inherit_scenario("sub", sub_path, fileformat="dat")

        assert len(list(sub_path.iterdir())) == 8
        assert len(list(sub_path.iterdir())) == 8

        with open(sub_path / "set_nodesdata.dat", "r") as subset:
            data = subset.read()
            sets = data.strip().split("\n")

        assert set(sets) == {"DE", "FR", "IT"}

    def test_load_package_fron_string(self, temporary_dat_files):
        dp = DataPackage(str(temporary_dat_files))
        dataframes = dp.inherit_scenario("base")

        assert set(dataframes["sets"]["set_nodesdata"]) == {"DE"}

    def test_inherit_scenario_at_init(self, temporary_dat_files):
        scenario = ScenarioData.from_path(
            temporary_dat_files,
            parent_files=None,
            version="latest",
            name="base",
            inherit=True,
        )

        assert set(scenario.set.nodesdata) == {"DE"}

    def test_inherit_scenario_from_str(self, temporary_dat_files):
        scenario = ScenarioData.from_path(
            str(temporary_dat_files),
            parent_files=None,
            version="latest",
            name="base",
            inherit=True,
        )

        assert set(scenario.set.nodesdata) == {"DE"}

    def test_scenario_wrong_keys(self, example_dataframes):
        wrong_dataframes = deepcopy(example_dataframes)
        wrong_dataframes["sets"]["set_wrong"] = ["WRONG"]
        with pytest.raises(KeyError) as e_info:
            scenario = ScenarioData.from_dataframes(wrong_dataframes)

    def test_container_factory_repr(self):
        MyClass = container_factory({"attribute": 1}, "MyClass")
        instance = MyClass()
        assert instance.__repr__() == "MyClass with the following items: ['attribute']"
        assert instance.__str__() == "MyClass with the following items: ['attribute']"

class TestRunner:

    def test_normal_run(self, tmp_path):
        results = tmp_path/"results"
        results.mkdir()
        code = run_remix(datadir=EXAMPLE_DATA_PATH, resultdir=results, resultfile="remix")

        assert code == 0
        assert (tmp_path / "results" / "remix.gdx").exists


    def test_failing_run(self, tmp_path):
        results = tmp_path/"results"
        results.mkdir()
        code = run_remix(datadir=tmp_path, resultdir=results, resultfile="remix")

        assert code == 3


class TestInstance:
    def test_instance_python_inference(self,example_dataframes):
        # remove sets
        example_dataframes_without_sets = deepcopy(example_dataframes)
        example_dataframes_without_sets["sets"] = {}
        
        model = Instance.from_dataframes(example_dataframes_without_sets)
        model.infer_set_data()
        dfs = model.get_dataframes()
        assert set(dfs["sets"].keys()) == {'set_nodesdata', 'set_years', 'set_converter_techs', 'set_indicators'}, "Unexpected sets"
        assert set(dfs["sets"]["set_nodesdata"]) == {"DE"}
        assert set(dfs["sets"]["set_years"]) == {"2050"}
        assert set(dfs["sets"]["set_converter_techs"]) == {"tech_a"}
        assert set(dfs["sets"]["set_indicators"]) == {"SystemCost"}

    def test_instance_python_inference_no_distancetypes(self,example_dataframes_distancetypes):
        from remix.framework.api.instance import NON_FILE_SETS
        example_dataframes_without_sets = deepcopy(example_dataframes_distancetypes)
        example_dataframes_without_sets["sets"] = {}
        model = Instance.from_dataframes(example_dataframes_without_sets)
    
        model.infer_set_data()

        dfs = model.get_dataframes()
        assert all(s not in set(dfs["sets"].keys()) for s in ["set_distancetypes", "set_profiletypes"])