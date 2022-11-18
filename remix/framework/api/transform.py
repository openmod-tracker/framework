from remix.framework.backend.polars import PolarsDataset
from remix.framework.api.dataset import DataPackage, DirectoryDataset
from remix.framework.api.instance import Instance
from pathlib import Path
import re

def transform_dataset(input_path, output, out_format="dat", map_format="dat", profile_format="wide", index_names=False):
    """Transform the input project data into other formats.

    Args:
        input_path (string, Path): Directory of the input dataset.
        output (_type_): Directory of the output dataset.
        out_format (str, optional): Format of the output dataset. Defaults to "dat".
        map_format (str, optional): Format of the map, if dat will produce a GAMS comaptible input. Defaults to "dat".
        profile_format (str, optional): Profile format, tall profiles have a single Value column, wide profiles have a column for each timestep. Defaults to "wide".
        index_names (bool, optional): If false the indexes will have no names, only works for csv. Defaults to False.
    Raises:
        ValueError: input_path must contain a valid remix input with only csv or dat files.
    """
    in_format = set([fil.suffix for fil in Path(input_path).iterdir()])
    if len(in_format) != 1:
        raise ValueError("The input dataset has mixed data. You need to either have only .csv or .dat files")
    in_format = list(in_format)[0]
    # check if we are dealing with non-named csvs
    if in_format == ".csv":
        non_set_map = [fil for fil in Path(input_path).iterdir() if ((not "set_" in fil.name) and (not "map_" in fil.name))]
        with open(non_set_map[0], "r") as check_file:
            first_line = check_file.readline()
            no_names = bool(re.search("\,\,+", first_line)) or bool(re.search("\,\s+\,\s+", first_line))
    else:
        no_names=False
    if (in_format == ".csv") and (not no_names) and ((out_format=="csv") and (index_names==True)):
        try:
            import polars as pl
            DataClass = PolarsDataset
        except ImportError:
            DataClass = DirectoryDataset
    elif (in_format == ".csv")  and no_names and ((out_format=="csv") and (index_names==True)):
        DataClass = Instance
    elif (in_format == ".dat") and ((out_format=="csv") and (index_names==True)):
        DataClass = Instance
    elif (in_format == ".csv")  and (not no_names) and ((out_format=="csv") and (index_names==False)):
        DataClass = Instance
    elif (in_format == ".dat") and ((out_format=="csv") and (map_format!="dat")):
        DataClass = Instance
    else:
        DataClass = DirectoryDataset

    data_package = DataPackage(input_path, dataset_class=DataClass, index_names=index_names)
    data_package.export(output, fileformat=out_format, map_format=map_format, profile_format=profile_format, index_names=index_names)


