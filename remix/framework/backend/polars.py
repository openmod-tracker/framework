import logging
from io import StringIO
from os.path import join
from pathlib import Path
import re
from remix.framework.api.dataset import DirectoryDataset
from remix.framework.schema.templates import sm
from remix.framework.tools.utilities import build_timeseries_range

try:
    import polars as pl
except ImportError as e:
    logging.warning("To use the polars backend install the polars library. Tip: use pip install remix.framework[polars]")
    pl = None


class PolarsDataset(DirectoryDataset):

    def __init__(self, **kwargs):
        if pl is None:
            raise ImportError("Please install the polars library to use this feature. Tip: use pip install remix.framework[polars]")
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

    def _get_file_schema(self, path=None):
        return self._schemas[Path(path).stem.lower()]

    def _merge_dfs(self, df_list, file_schema=None):
        """Function to merge list of polars DataFrames to one common DataFrame

        Parameters
        ----------
        df_list : list
            list of polars DataFrames
        file_schema : dict
            Schema

        Returns
        -------
        polars.DataFrame
            single polars DataFrame
        """
        all_columns = [col["name"] for col in file_schema["fields"]]
        index_columns = [fk["fields"][0] for fk in file_schema["foreignKeys"]]
        value_columns = [col for col in all_columns if col not in index_columns]
        if len(df_list) > 0:
            df_out = pl.concat(df_list)
            value_columns = [pl.col(vc).last()  for vc in value_columns if vc in df_out.columns]
            if "Value" in df_out.columns:
                df_out = df_out.pivot(values="Value", index=index_columns[:-1], columns=index_columns[-1])
            if len(value_columns) != 0:
                if "t0001" not in df_out.columns:
                    df_out.groupby(by=index_columns).agg(value_columns)
                else:
                    index_columns = [ix for ix in index_columns if ix.lower() not in ["timemodel"]]
                    value_columns =[pl.col(vc).last() for vc in  build_timeseries_range()]
                    df_out.groupby(by=index_columns).agg(value_columns)
                df_out = df_out.fill_nan(0)
        else:
            df_out = pl.DataFrame()

        return df_out

    def _get_limited_df(self, df, file, _logger=None, file_schema=None):
        """
        Limit a DataFrame to 80,000 lines.

        Args:
            df (polars.DataFrame): Original DataFrame from raw input data.
            file (str): Path of the input file
            _logger (_type_, optional): _description_. Defaults to None.

        Returns:
            polars.DataFrame: Rounded data conform with the 80,000 lines limit of
            GAMS
        """
        all_columns = [col["name"] for col in file_schema["fields"]]
        index_columns = [fk["fields"][0] for fk in file_schema["foreignKeys"] if fk["fields"][0] .lower() not in ["timemodel"]]
        for digits in [None, 4, 3, 2, 1, 0]:
            if digits is None:
                df_new = df
                textbuf = StringIO(df_new.write_csv())
            else:
                value_columns =[pl.col(vc).round(decimals=digits).last() for vc in build_timeseries_range()]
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

    def write_map_file(self, data, parent, name, extension, **kwargs):
        filename = name + extension
        map_format = kwargs.get("map_format", "dat")
        if map_format == "dat":
            data = data.with_column(pl.lit(" . ").alias("middle"))
            data = data.select(pl.concat_str([data.columns[0], data.columns[2], data.columns[1]]))
            data.columns = [""]
        data.write_csv(join(parent, filename),has_header=True)

    def write_parameter_file(self, data, parent, name, extension, **kwargs):
        filename = name + extension
        self.logger(f"Inheriting data for file {name}")
        data.write_csv(join(parent, filename))

    def write_profile_file(self, data, parent, name, extension, **kwargs):
        profile_format = kwargs.get("profile_format", "wide")
        if profile_format == "tall":
            index_columns = [c for c in data.columns if not re.match("t\d\d\d\d", c)]
            value_cols = [c for c in data.columns if re.match("t\d\d\d\d", c)]
            data = data.melt(id_vars=index_columns, value_vars=value_cols, value_name="Value", variable_name="timeModel")
        self.write_parameter_file(data, parent, name, extension, **kwargs)

    def read_file(self, _input: str):
        """This interface was added to have flexible input file reading."""
        if self._schemas is None:
            self._schemas = {k.lower(): v for k, v in sm.get_schemas().items()}
        if "map_" in _input:
            dataframe = pl.read_csv(_input,has_header=True)
            file_schema = self._schemas[Path(_input).stem.lower()]
            index_columns = [fk["fields"][0] for fk in file_schema["foreignKeys"] if fk["fields"][0]]
            if not (set([id.lower() for id in index_columns]) == set([id.lower() for id in dataframe.columns])):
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
        
    def write(self, output_path=None, inspect=False, map_format="dat", profile_format="wide", **kwargs):
        """The polars dataset can only write with fileformat 'csv'."""
        dataframes = super().write(output_path=output_path, inspect=inspect, fileformat="csv",map_format=map_format,profile_format=profile_format, **kwargs)
        return dataframes