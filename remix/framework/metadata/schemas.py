from pandas import DataFrame

from remix.framework.metadata.manager import Manager
from remix.framework.tools.utilities import build_timeseries_range

PROFILEIDS = ["profile", "timeseries"]


sm = Manager()


is_timeseries = lambda name: any([identifier in name.lower()
                                    for identifier in PROFILEIDS])
is_map = lambda name: "map_" in name.lower()

def default_dataframes(version="latest", template=None, 
                       index_names=False, column_names=False,
                       flat=False) -> dict:
    """Build a dictionary with default dataframe values. This can be used as a reference to build model instances.

    Args:
        version (str, optional): Model version to be fetched from the schemas. Defaults to "latest".
        template (dict, optional): Template with elements to be considered. Defaults to None.
        index_names (bool, optional): If True, the index names will appear in the dataframes. Defaults to False.
        column_names (bool, optional): If True, the empty dataframes will be given default columns. Defaults to False.
        flat (bool, optional): If True, the dictionary won't have its upper level. Defaults to False.

    Returns:
        dict: Dictionary with the requested dataframes.
    """
    schemas = sm.get_schemas(version)
    schemas = {k.lower(): v for k, v in schemas.items()}
    _parameters = {k: v for k, v in schemas.items(
        ) if not k.lower().startswith("set_")}
    _parameters = {k: v for k, v in _parameters.items(
        ) if not k.lower() == "version"}

    parameters = {}
    timeseries = {}
    maps = {}
    if template is not None:
        template["parameters"] = {k.lower():v for k, v in template["parameters"].items()}
        template["profiles"] = [p.lower() for p in template["profiles"]]
        template["maps"] = [m.lower() for m in template["maps"]]
    for k, v in _parameters.items():
        if not (is_timeseries(k) or is_map(k)):
            if template is None:
                parameters[k] = empty_dataframe(v, index_names, column_names)
            else:
                if k in template["parameters"]:
                    parameters[k] = empty_dataframe(v, index_names, column_names, column_templates=template["parameters"][k])
                else:
                    continue
        elif is_timeseries(k):
            if template is None:
                timeseries[k] = empty_profile(v, index_names, column_names)
            else:
                if k in template["profiles"]:
                    timeseries[k] = empty_profile(v, index_names, column_names)
                else:
                    continue
        elif is_map(k):
            if template is None:
                maps[k] = empty_dataframe(v, index_names, column_names)
            else:
                if k in template["maps"]:
                    maps[k] = empty_dataframe(v, index_names, column_names)
                else:
                    continue
    if template is None:
        sets =  {k: [] for k, _ in schemas.items()
                        if k.lower().startswith("set_")}
    else:
        sets = {s: [] for s in infer_sets(template, schemas)}
    if flat:
        dictionary = {}
        for element in [parameters, sets, maps, timeseries]:
            dictionary.update(element)
    else:
        dictionary = {"sets": sets, "parameters": parameters,
            "timeseries": timeseries, "maps": maps}
    return dictionary

def distribute_dictionary(dictionary):
    """Helper function to transform from a flat format dictioanry to a deep one.

    Args:
        dictionary (dict): Dictionary with flat REMix parameters.

    Returns:
        dict: Deep dictionary.
    """
    _parameters = {k: v for k, v in dictionary.items(
        ) if not k.lower().startswith("set_")}
    _parameters = {k: v for k, v in _parameters.items(
        ) if not k.lower() == "version"}
    parameters = {k: v
                  for k, v in _parameters.items()
                  if not (is_timeseries(k) or is_map(k))}
    timeseries = {k: v
                  for k, v in _parameters.items() if is_timeseries(k)}
    maps = {k: v
                  for k, v in _parameters.items() if is_map(k)}
    sets =  {k: v for k, v in dictionary.items()
                     if k.lower().startswith("set_")}
    new = {"sets": sets, "parameters": parameters,
            "timeseries": timeseries, "maps": maps}
    return new

def empty_dataframe(schema, index_names=False, column_names=False, column_templates=None):
    """Helper function to generate an empty dataframe based on schema.

    Args:
        schema (dict): Schema of the tabular data.
        index_names (bool, optional): If True, the index names will be added. Defaults to False.
        column_names (bool, optional): If True, the column names will be added. Defaults to False.
        column_templates (list, optional): A list of the columns that you want to use. Good for simplicity.

    Returns:
        DataFrame: Empty dataframe.
    """
    all_columns = [col["name"] for col in schema["fields"]]
    index_columns = [fk["fields"][0] for fk in schema["foreignKeys"]]
    value_columns = [col for col in all_columns if col not in index_columns]
    if column_names:
        if column_templates is None:
            out_columns = value_columns
        else:
            if len([col for col in column_templates if col in value_columns]) == 0:
                # Wrong names or empty columns were given
                out_columns = value_columns
            else:
                out_columns = [col for col in column_templates if col in value_columns]
        complete_columns = index_columns.copy()
        complete_columns.extend(out_columns)
        df = DataFrame({col: [] for col in complete_columns})
        df = df.set_index(index_columns)
        if index_names:
            df.index.names = df.index.names
        else:
            df.index.names = [None] * len(df.index.levels)
    else:
        df = DataFrame()
    return df

def empty_profile(schema, index_names=False, column_names=False):
    """Helper function to build an empty profile dataframe.

    Args:
        schema (dict): Schema of the profile.
        index_names (bool, optional): If True, index will have names. Defaults to False.
        column_names (bool, optional): If True, default time columns will be added. Defaults to False.

    Returns:
        _type_: _description_
    """
    if column_names:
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
    else:
        profile = DataFrame()
    return profile

def infer_sets(template, schemas):
    """Infer sets from a dictionary of maps, parameters and profiles. Both schemas and elements should be lower cased.

    Args:
        template (dict): Template containing a list of the explored elements.
        schemas (dict): REMix schemas used to get the sets from.

    Returns:
        set: set containing the sets.
    """
    sets = set()
    for parameter in template["parameters"]:
        this_schema = schemas[parameter]
        this_sets = [fk["reference"]["resource"] for fk in this_schema["foreignKeys"]]
        sets.update(this_sets)
    for profile in template["profiles"]:
        this_schema = schemas[profile]
        this_sets = [fk["reference"]["resource"] for fk in this_schema["foreignKeys"]]
        sets.update(this_sets)
    for mp in template["maps"]:
        this_schema = schemas[mp]
        this_sets = [fk["reference"]["resource"] for fk in this_schema["foreignKeys"]]
        sets.update(this_sets)
    return sets

pass