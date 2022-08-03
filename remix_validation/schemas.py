from remixmetadata.schemas import SchemaManager
from pandas import DataFrame
from .functions import build_timeseries_range

PROFILEIDS = ["profile", "timeseries"]


sm = SchemaManager()


is_timeseries = lambda name: any([identifier in name.lower() 
                                    for identifier in PROFILEIDS])
is_map = lambda name: "map_" in name.lower()

def default_dataframes(version="latest", index_names=False):
    schemas = sm.get_schemas(version)
    schemas = {k.lower(): v for k, v in schemas.items()}
    _parameters = {k: v for k, v in schemas.items(
        ) if not k.lower().startswith("set_")}
    _parameters = {k: v for k, v in _parameters.items(
        ) if not k.lower() == "version"}
    parameters = {k: empty_dataframe(v, index_names) 
                  for k, v in _parameters.items() 
                  if not (is_timeseries(k) or is_map(k))}
    timeseries = {k: empty_profile(v, index_names) 
                  for k, v in _parameters.items() if is_timeseries(k)}
    maps = {k: empty_profile(v, index_names) 
                  for k, v in _parameters.items() if is_map(k)}
    sets =  {k: [] for k, _ in schemas.items()
                     if k.lower().startswith("set_")}
    return {"sets": sets, "parameters": parameters, 
            "timeseries": timeseries, "maps": maps}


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