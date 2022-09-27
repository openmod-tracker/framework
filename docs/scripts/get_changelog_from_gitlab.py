import requests
import os
import json
from pathlib import Path

TARGET = Path("./docs/changelog.md").resolve()
BASE_URL = "https://gitlab.dlr.de/remix/framework/-/releases/{}"

def main():
    if "CI_JOB_TOKEN" in os.environ:
        job_token = os.environ["CI_JOB_TOKEN"]
        headers = {f"JOB-TOKEN":f"{job_token}"}
    elif "GITLAB_PRIVATE_TOKEN" in os.environ:
        local_api_token = os.environ["GITLAB_PRIVATE_TOKEN"]
        headers = {"PRIVATE-TOKEN":f"{local_api_token}"}
    else:
        print("No valid token found")
        output = "## Something went wrong :("
        with open(TARGET, "w") as fil:
            fil.write(output)
        return 0

    r=requests.get("https://gitlab.dlr.de/api/v4/projects/5228/releases", headers=headers)
    
    content = json.loads(r.text)
    output = "# Changelog\n\n"
    for element in content:
        output += build_single_release_string(element)

    if len(output) != 0:
        with open(TARGET, "w") as fil:
            fil.write(output)

    return 0


def build_single_release_string(element):
    tag_name = element["tag_name"]
    name = element["name"]
    date = element["released_at"]
    description = element["description"]

    formated_url = BASE_URL.format(tag_name)
    link = f"## [{name}]({formated_url})\r\n\r\n"
    description = description.replace("# ", "## ")
    description = description.replace("## ", "### ")

    string = link + description + "\r\n\r\n"
    return string

if __name__ == "__main__":
    main()