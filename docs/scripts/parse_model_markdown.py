from pathlib import PurePath, Path
import os 
from glob import glob
import re

MODEL_DIRECTORY = Path("../../model/").resolve()
TARGET_DIRECTORY = Path("../tech").resolve()
HEADER = "| Name | Description |\n"
SEPARATOR =  "| ------ | ------ |\n"
GENERIC = "| {0} | {1} |\n"

file_list = [os.path.join(root, cur_file)
             for root, dirs, files in os.walk(MODEL_DIRECTORY)
             for cur_file in files
             if (".gms" in cur_file)]
target_files = {s: s.replace(str(MODEL_DIRECTORY),str(TARGET_DIRECTORY)).replace(".gms",".md") for s in file_list}


def main():
    os.makedirs(TARGET_DIRECTORY, exist_ok=True)
    for gams_file in file_list:
        md, tables = extract_data(gams_file)
        out_md = "".join([l.strip("\s") for l in md])
        table_dict = parse_all_tables(tables)
        placeholders = get_placeholder_dict(out_md)
        placeholders.update(table_dict)
        out_md = out_md.format(**placeholders)
        out_path = target_files[gams_file]
        write_out(out_md,out_path)

def parse_all_tables(tables):
    names_tables = [parse_markdown_table(t) for t in tables]
    table_dict = {n:t for n,t in names_tables}
    return table_dict

def get_placeholder_dict(out_md):
    all_placeholders = re.findall("\{(.*?)\}", example)
    return {p: "" for p in all_placeholders}
    
def extract_data(model_file):
    with open(model_file, "r") as f:
        lines = f.readlines()
    chunk = "".join(lines)
    markdown = get_markdown(lines)
    tables = get_tables(chunk)
    return markdown, tables

def get_markdown(string_lines):
    markdown = [l for l in string_lines if l.startswith("* //")]
    markdown = [m.replace("* //", "").strip("/s") for m in markdown]
    return markdown

def get_tables(chunk):
    all_tables = re.findall(r'(?s)(\*\s\/\/\s\{table_.*?)(?=/;)', chunk, re.IGNORECASE)
    return all_tables

def parse_markdown_table(raw):
    raw_list = raw.split("\n")
    name = raw_list[0].replace("* //", "").strip().replace("{","").replace("}","")
    elements = [l.strip() for l in t[0].split("\n") if len(l.strip()) != 0]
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