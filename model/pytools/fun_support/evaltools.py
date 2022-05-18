# collection of functions to evaluate REMix results
import gamstransfer as gt


def read_remix_gdx_all(gdx_path):
    """Function to read in *.gdx file into dictionary of Pandas DataFrames with GAMS Transfer

    Args:
        gdx_path (str):
            path to result.gdx file

    Returns:
        dictionary of Pandas DataFrames: in shape to run with REMix evaluation scripts
    """
    gt_container = gt.Container(gdx_path)
    results = {}
    for symbol in gt_container.data.keys():
        if gt_container.data[symbol].records is not None:
            df = gt_container.data[symbol].records
            df = df.rename(
                columns={
                    col: "_".join(col.split("_")[:-1])
                    for col in df.columns
                    if "_" in col
                }
            )
            df = df.set_index(df.columns.to_list()[:-1])

            results[symbol] = df

    return results


def read_remix_gdx_symbol(gt_container, gdx_symbol):
    """Function to read in gdx files into Pandas DataFrames with GAMS Transfer

    Args:
        gt_container (GamsTransfer container):
            example: gt_container = gamstransfer.Container("results.gdx")

        gdx_symbol (str):
            string of gdx_symbol in REMix model output, e.g. "converter_caps", "commodity_balance", ...

    Returns:
        Pandas DataFrame: in shape to run with REMix evaluation scripts
    """
    df = gt_container.data[gdx_symbol].records.copy()
    df = df.rename(
        columns={col: "_".join(col.split("_")[:-1]) for col in df.columns if "_" in col}
    )
    df = df.set_index(df.columns.to_list()[:-1])

    return df
