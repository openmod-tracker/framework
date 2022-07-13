from remixmetadata.schemas import SchemaManager
from pandas import DataFrame
# Importing schema manager
TIMESERIESIDS = ["profile", "timeseries"]

sm = SchemaManager()

def default_dataframes(version="latest"):
    schemas = sm.get_schemas(version)
    schemas = {k.lower(): v for k, v in schemas.items()}
    _parameters = {k: v for k, v in schemas.items(
        ) if not k.lower().startswith("set_")}
    _parameters = {k: v for k, v in _parameters.items(
        ) if not k.lower() == "version"}
    parameters = {k: DataFrame() for k, v in _parameters.items() if not any(
            [identifier in k.lower() for identifier in TIMESERIESIDS])}
    timeseries = {k: DataFrame() for k, v in _parameters.items() if any(
            [identifier in k.lower() for identifier in TIMESERIESIDS])}
    sets =  {k: [] for k, v in schemas.items()
                     if k.lower().startswith("set_")}
    return {"sets": sets, "parameters": parameters, "timeseries": timeseries}