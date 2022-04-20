# %%
from pathlib import PurePath, Path
import os 
from glob import glob
import re

MODEL_DIRECTORY = Path("./model/").resolve()
TARGET_DIRECTORY = Path("./docs/tech").resolve()

HEADER = "| Name | Description |\n"
SEPARATOR =  "| ------ | ------ |\n"
GENERIC = "| {0} | {1} |\n"

file_list = [os.path.join(root, cur_file)
             for root, dirs, files in os.walk(MODEL_DIRECTORY)
             for cur_file in files
             if (".gms" in cur_file)]
target_files = {s: s.replace(str(MODEL_DIRECTORY),str(TARGET_DIRECTORY)).replace(".gms",".md") for s in file_list}

# %%
def main():
    os.makedirs(TARGET_DIRECTORY, exist_ok=True)
    for gams_file in file_list:
        # Extract data from the .gms files
        md, tables = extract_data(gams_file)
        # Construct the markdown file templates
        out_md = "".join([l.strip("\s") for l in md])
        # Construct map of markdowntables
        names_tables = [parse_markdown_table(t) for t in tables]
        table_dict = {n:t for n,t in names_tables}
        # Construct map of equations
        equation_dict = {} # TODO: Implement equation dict function
        # Construct map of placeholders with default empty value
        all_placeholders = re.findall("\{(.*?)\}", out_md)
        placeholders = {p: "" for p in all_placeholders}
        # Update the placeholders with the table values
        placeholders.update(table_dict)
        # Update the placeholders with the equation values
        placeholders.update(equation_dict)
        # Use the placeholder map to apply the format into the markdown file
        out_md = out_md.format(**placeholders)
        # Find the output path using a map
        out_path = target_files[gams_file]
        # Write the output file
        write_out(out_md,out_path)

def extract_data(model_file: Path):
    """Open model_file and extract the markdown templates [markdown],
    and the raw parameter tables [tables]
    """
    with open(model_file, "r") as f:
        lines = f.readlines()
    chunk = "".join(lines)
    markdown = get_markdown(lines)
    tables = get_tables(chunk)
    return markdown, tables

def get_markdown(string_lines):
    """Look for all the lines containing * // in the file and return them as a list 
    """
    markdown = [l for l in string_lines if l.startswith("* //")]
    markdown = [m.replace("* //", "").strip("/s") for m in markdown]
    return markdown

def get_tables(chunk):
    """Find parameter tables based on a regex pattern
    """
    all_tables = re.findall(r'(?s)(\*\s\/\/\s\{table_.*?)(?=/;)', chunk, re.IGNORECASE)
    return all_tables

def parse_markdown_table(raw):
    """Transform the list of parameter strings into a markdown table.
    """
    raw_list = raw.split("\n")
    name = raw_list[0].replace("* //", "").strip().replace("{","").replace("}","")
    elements = [l.strip() for l in raw_list if len(l.strip()) != 0]
    elements = [e for e in elements if re.match(r"\w+\s+\"\w+",e)]
    elements = [re.sub("\s\s+", ",",e).split(",") for e in elements]
    elements = [[sub.replace("\"", "") for sub in e if len(sub)>0] for e in elements]
    table = "\n" + HEADER + SEPARATOR
    for element in elements:
        table += GENERIC.format(*element)
    return name, table

def write_out(chunk, filepath):
    if len(chunk) != 0:
        with open(filepath, "w") as fil:
            fil.write(chunk)

if __name__=="__main__":
    main()
# %%
