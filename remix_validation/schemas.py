from remixmetadata.schemas import SchemaManager
from pandas import DataFrame, Series
from .functions import build_timeseries_range
# Importing schema manager
TIMESERIESIDS = ["profile", "timeseries"]

sm = SchemaManager()

def default_dataframes(version="latest", index_names=False):
    schemas = sm.get_schemas(version)
    schemas = {k.lower(): v for k, v in schemas.items()}
    _parameters = {k: v for k, v in schemas.items(
        ) if not k.lower().startswith("set_")}
    _parameters = {k: v for k, v in _parameters.items(
        ) if not k.lower() == "version"}
    parameters = {k: empty_dataframe(v, index_names) 
                  for k, v in _parameters.items() if not any(
            [identifier in k.lower() for identifier in TIMESERIESIDS])}
    timeseries = {k: empty_profile(v, index_names) 
                  for k, v in _parameters.items() if any(
            [identifier in k.lower() for identifier in TIMESERIESIDS])}
    sets =  {k: [] for k, v in schemas.items()
                     if k.lower().startswith("set_")}
    return {"sets": sets, "parameters": parameters, "timeseries": timeseries}


def empty_dataframe(schema, index_names=False):
    df = DataFrame({col["name"]: [] for col in schema["fields"]})
    df = df.set_index([fk["fields"][0] for fk in schema["foreignKeys"]])
    if index_names:
        df.index.names = df.index.names
    else:
        df.index.names = [None] * len(df.index.levels)
    return df

def empty_profile(schema, index_names=False):
    df = DataFrame({col["name"]: [] for col in schema["fields"]})
    df = df.set_index([fk["fields"][0] 
                     for fk in schema["foreignKeys"] 
                     if fk["fields"][0].lower() != "timemodel"] )                
    if index_names:
        df.index.names = df.index.names
    else:
        df.index.names = [None] * len(df.index.levels)
    names = build_timeseries_range()
    profile = DataFrame(columns=names, index=df.index)
    return profile