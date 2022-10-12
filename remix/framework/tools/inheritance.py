from pathlib import Path

from remix.framework.api.dataset import DataPackage


def main_inheritance(
    scr_dir, base_path, scen_dir, roundts=0, fileformat="dat", _logger=lambda x: None
):
    # Currently file format is ignored, Datapackage will try to infer.
    scenario = Path(scen_dir).as_posix()
    if scenario == ".":
        scenario = "base"
    data_package = DataPackage(base_path, roundts=roundts, logger=_logger)
    data_package.inherit_scenario(scenario, scr_dir, fileformat=".csv")
