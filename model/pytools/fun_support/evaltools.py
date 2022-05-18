# collection of functions to evaluate REMix results
import gamstransfer as gt
import os
from subprocess import Popen, PIPE


def run_remix_model(
    model_dir: str, data_path: str, result_path: str, result_file="remix", *clargs: str
):
    """Function to run REMix model

    Args:
        model_dir (str): relative or absolute path to REMix model directory
        data_path (str): path to data directory relative to model_dir
        result_path (str): path to results directory relative to model_dir
        result_file (str): _description_

        example usage:
            run_remix_model(model_dir, data_path, )
    """
    remix_parameters = {
        "scendir": data_path,
        "resultdir": result_path,
        "resultfile": result_file,
    }
    remix_call = ["gams", "run_miso.gms"]

    for key, val in remix_parameters.items():
        remix_call.append("--{}={}".format(key, val))

    if clargs:
        remix_call.extend(iter(clargs))

    cwd = os.getcwd()
    os.chdir(model_dir)

    try:
        process = Popen(remix_call, stdout=PIPE)
    except process.returncode == 0:
        os.chdir(cwd)

    os.chdir(cwd)

    # Poll process.stdout to show stdout live
    while True:
        output = process.stdout.readline()
        if process.poll() is not None:
            break
        if output:
            print(output.strip().decode("ascii"))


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
