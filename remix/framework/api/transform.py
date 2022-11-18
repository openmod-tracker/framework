from remix.framework.backend.polars import PolarsDataset
from remix.framework.api.dataset import DataPackage
from remix.framework.api.instance import Instance
from pathlib import Path

def transform_dataset(input, output, out_format="dat", map_format="dat", profile_format="wide", index_names=False):
    # check input format
    in_format = [fil.split(".")[-1] for fil in Path(input).iterdir()]
    if all(out_format=="csv", index_names==True):
        try:
            import polars as pl
            data_class = PolarsDataset
        except ImportError:
            data_class = DataPackage
    else:
        data_class = Instance
    input_dataset = DataPackage


