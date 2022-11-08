from email.mime import base
import jupytext as jt
import sys
import glob
from pathlib import Path
import re
TUTORIALS_PATH = "tutorials"
TARGET_DIRECTORY = "docs/tutorials"
def main():
    if len(sys.argv) > 1:
        base_dir = sys.argv[1]       
    else:
        base_dir = "."

    parse_markdown_from_tutorials(base_directory=base_dir)

def parse_markdown_from_tutorials(base_directory):

    tutorial_base = Path(base_directory).joinpath(TUTORIALS_PATH)
    tutorial_directories = glob.glob(tutorial_base.as_posix() + "/tutorial_[0-9][0-9]")
    output_path = Path(base_directory).joinpath(TARGET_DIRECTORY)
    output_path.mkdir(exist_ok=True, parents=True)
    for tutorial_directoy in tutorial_directories:
        tutorial_number = re.search(r"\_(\d\d)", tutorial_directoy)[1]
        tutorial_parts = glob.glob(Path(tutorial_directoy).as_posix() + "/tutorial*.py")
        # sorting in case it is accessed randomly
        tutorial_parts.sort(key=lambda x: re.search("_\d\d(\w)_", x)[1])
        current_tutorial = ""
        for part in tutorial_parts:
            compiled = jt.read(part)
            parsed = jt.writes(compiled, "md")
            current_tutorial +=parsed
        
        if tutorial_number is not None:
            name = f"tutorial-{tutorial_number}.md"
            with open(output_path.joinpath(name), "w") as output_file:
                output_file.write(current_tutorial)

if __name__=="__main__":
    main()