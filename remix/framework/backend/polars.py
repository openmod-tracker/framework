from remix.framework.api.dataset import DirectoryDataset
from remix.framework.schema.templates import sm
from remix.framework.tools.utilities import build_timeseries_range
from pathlib import Path
from io import StringIO
from os.path import join
import logging

try:
    import polars as pl
except ImportError as e:
    logging.warning("To use the pola.rs backend install the polars library. Tip: use pip install remix[polars]")
    pl = None

def get_limited_df(df, file, _logger=None, file_schema=None):
    """
    Limit a DataFrame to 80,000 lines.

    Args:
        df (pandas.DataFrame): Original DataFrame from raw input data.
        file (str): Path of the input file
        _logger (_type_, optional): _description_. Defaults to None.

    Returns:
        pandas.DataFrame: Rounded data conform with the 80,000 lines limit of
        GAMS
    """
    all_columns = [col["name"] for col in file_schema["fields"]]
    index_columns = [fk["fields"][0] for fk in file_schema["foreignKeys"] if fk["fields"][0] .lower() not in ["timemodel"]]
    for digits in [None, 4, 3, 2, 1, 0]:
        if digits is None:
            df_new = df
            textbuf = StringIO(df_new.write_csv())
        else:
            value_columns =[pl.col(vc).round(decimals=digits).last() for vc in  build_timeseries_range()]
            df_new = df.groupby(index_columns).agg(value_columns)
            textbuf = StringIO(df_new.write_csv())
        lmax = max([len(l) for l in textbuf.getvalue().splitlines()])
        if lmax < 80e3:
            if _logger is not None:
                _logger(
                    "Maximum line length {} for file {} - continuing".format(lmax, file)
                )
            return df_new
        else:
            if _logger is not None:
                _logger(
                    "Maximum line length {} for file {} - automatic rounding to fewer digits".format(
                        lmax, file
                    )
                )
    return df_new
    
def merge_dfs(df_list, schema):
    """Function to merge list of Pandas DataFrames to one common DataFrame

    Args:
        df_list (list of pandas.DataFrames):
            list of Pandas DataFrames

    Returns:
        pandas.DataFrame: single Pandas DataFrame
    """
    all_columns = [col["name"] for col in schema["fields"]]
    index_columns = [fk["fields"][0] for fk in schema["foreignKeys"]]
    value_columns = [col for col in all_columns if col not in index_columns]
    if len(df_list) > 0:
        df_out = pl.concat(df_list)
        value_columns = [pl.col(vc).last()  for vc in value_columns if vc in df_out.columns]
        if len(value_columns) != 0:
            try:
                df_out.groupby(by=index_columns).agg(value_columns)
            except IndexError:
                index_columns = [ix for ix in index_columns if ix.lower() not in ["timemodel"]]
                value_columns =[pl.col(vc).last() for vc in  build_timeseries_range()]
                df_out.groupby(by=index_columns).agg(value_columns)
            df_out = df_out.fill_nan(0)
    else:
        df_out = pl.DataFrame()

    return df_out

class PolarsDataset(DirectoryDataset):

    def __init__(self, **kwargs):
        if pl is None:
            raise ImportError("Please install the polars library to use this feature. Tip: use pip install remix[polars]")
        super().__init__(**kwargs)

    def _inherit_sets(self):
        files = {}
        for name, path_list in self.sets.items():
            if len(path_list) > 1:
                path_list.sort(key=lambda x: len(Path(x).parents))
                self.logger(f"{name} was inherited from {path_list[-1]}")
            dataframe = self.read_file(
                path_list[-1]
            )
            setlist = dataframe["set"].to_list()
            _name = name.replace(".dat", "").replace(".csv", "").lower()
            files[_name] = setlist
        return files

    def _inherit_parameters(self):
        files = {}
        for name, path_list in self.parameters.items():
            path_list.sort(key=lambda x: len(Path(x).parents))
            df_list = [
                self.read_file(path) for path in path_list
            ]
            df_list = [frame for frame in df_list if frame is not None]
            file_schema = self._schemas[Path(path_list[0]).stem.lower()]
            dataframe = merge_dfs(df_list, file_schema)
            _name = name.replace(".dat", "").replace(".csv", "").lower()
            files[_name] = dataframe
        return files

    def _inherit_maps(self):
        files = {}
        for name, path_list in self.maps.items():
            path_list.sort(key=lambda x: len(Path(x).parents))
            df_list = [
                self.read_file(path) for path in path_list
            ]
            df_list = [frame for frame in df_list if frame is not None]
            file_schema = self._schemas[Path(path_list[0]).stem.lower()]
            dataframe = merge_dfs(df_list, file_schema)
            files[name.replace(".dat", "").replace(".csv", "").lower()] = dataframe
        return files

    def _inherit_timeseries(self):
        files = {}
        for name, path_list in self.timeseries.items():
            path_list.sort(key=lambda x: len(Path(x).parents))
            df_list = [
                self.read_file(path) for path in path_list
            ] 
            df_list = [frame for frame in df_list if frame is not None]
            file_schema = self._schemas[Path(path_list[0]).stem.lower()]
            dataframe = merge_dfs(df_list, file_schema)
            if self.roundts:
                dataframe = get_limited_df(dataframe, name, _logger=self.logger, file_schema=file_schema)
            files[name.replace(".dat", "").replace(".csv", "").lower()] = dataframe
        return files

    def write_map_file(self, data, parent, name, extension):
        filename = name + extension
        data = data.with_column(pl.lit(" . ").alias("middle"))
        data = data.select(pl.concat_str([data.columns[0], data.columns[2], data.columns[1]]))
        data.write_csv(join(parent, filename),has_header=False)


    def write_parameter_file(self, data, parent, name, extension):
        filename = name + extension
        if isinstance(data, list):
            data = merge_dfs(data)
        self.logger(f"Inheriting data for file {name}")
        data.write_csv(join(parent, filename))

    def write_profile_file(self, data, parent, name, extension):
        self.write_parameter_file(data, parent, name, extension)

    def read_file(self, _input: str):
        """This interface was added to have flexible input file reading."""
        if self._schemas is None:
            self._schemas = {k.lower(): v for k, v in sm.get_schemas().items()}
        if "map_" in _input:
            dataframe = pl.read_csv(_input,has_header=True)
            file_schema = self._schemas[Path(_input).stem.lower()]
            index_columns = [fk["fields"][0] for fk in file_schema["foreignKeys"] if fk["fields"][0]]
            dataframe.columns = ["map"]
            dataframe = dataframe.with_columns([
                        pl.col('map'),
                        *[pl.col('map').apply(lambda s, i=i: s.split(' . ')[i]).alias(col_name)
                        for i, col_name in enumerate(index_columns)]
                    ])
            dataframe = dataframe.select(index_columns)
        else:
            if "set_" in _input:
                has_header=False
                columns = ["set"]
            else:
                has_header=True
                columns=None
            dataframe = pl.read_csv(_input,has_header=has_header, new_columns=columns)           
        return dataframe