# -*- coding: utf-8 -*-
from __future__ import unicode_literals

import os
from remix.framework import __version__


extensions = [
    "myst_parser",
    "sphinx.ext.autodoc",
    "sphinx.ext.autosummary",
    "sphinx.ext.coverage",
    "sphinx.ext.doctest",
    "sphinx.ext.extlinks",
    "sphinx.ext.ifconfig",
    "sphinx.ext.napoleon",
    "sphinx.ext.todo",
    "sphinx.ext.viewcode",
    "sphinx_copybutton",
    "sphinx_design",
    "sphinxcontrib.bibtex",
    "sphinx.ext.mathjax",
    "sphinx_multiversion",
]

bibtex_bibfiles = ["references.bib"]

myst_enable_extensions = [
    "dollarmath",
]
source_suffix = [".md", ".rst"]
master_doc = "index"
project = "REMix"
year = "2022"
author = "DLR"
copyright = "{0}, {1}".format(year, author)
version, release = __version__.split(" - ")

extlinks = {
    "issue": ("https://gitlab.com/remix/framework/issues/%s", "#%s"),
    "pr": ("https://gitlab.com/remix/framework/pull/%s", "PR #%s"),
}
# on_rtd is whether we are on readthedocs.org
on_rtd = os.environ.get("READTHEDOCS", None) == "True"
root_doc = "index"

pygments_style = "trac"
html_theme = "pydata_sphinx_theme"
html_logo = html_logo = "_static/images/logo.png"
html_favicon = "_static/images/logo.png"
html_sourcelink_suffix = ""

smartquotes = False
html_last_updated_fmt = "%b %d, %Y"
html_split_index = False

html_short_title = "%s-%s" % (project, version)
templates_path = ["_templates"]
html_static_path = ["_static"]
html_css_files = ["css/custom.css"]


# Define the json_url for our version switcher.
json_url = "https://remix.pages.gitlab.dlr.de/framework/_static/versions.json"

# Define the version we use for matching in the version switcher.
version_match = os.environ.get("READTHEDOCS_VERSION")
# If READTHEDOCS_VERSION doesn't exist, we're not on RTD
# If it is an integer, we're in a PR build and the version isn't correct.
if not version_match or version_match.isdigit():
    # For local development, infer the version to match from the package.
    if "dev" in release or "rc" in release:
        version_match = "latest"
        # We want to keep the relative reference if we are in dev mode
        # but we want the whole url if we are effectively in a released version
        json_url = "_static/switcher.json"
    else:
        version_match = release

html_theme_options = {
    "external_links": [
        {
            "url": "https://gitlab.dlr.de/remix/framework/-/releases",
            "name": "Changelog",
        },
    ],
    "gitlab_url": "https://gitlab.dlr.de/remix/framework",
    "header_links_before_dropdown": 5,
    "logo": {
        "text": "REMix",
        "image_dark": "_static/images/logo.svg",
    },
    "use_edit_page_button": True,
    "show_toc_level": 1,
    "navbar_align": "left",
    "navbar_center": ["navbar-nav"],
    "announcement": "",
    "show_nav_level": 1,
    "navbar_start": ["navbar-logo"],
    "navbar_end": ["version-switcher", "theme-switcher", "navbar-icon-links"],
    "footer_items": ["copyright", "sphinx-version"],
    "switcher": {
        "version_match": version_match,
        "json_url": json_url,
    },
}

html_context = {
    "gitlab_user": "remix",
    "gitlab_repo": "framework",
    "gitlab_version": "dev",
    "doc_path": "docs",
}

napoleon_use_ivar = True
napoleon_use_rtype = False
napoleon_use_param = False


smv_tag_whitelist = r'^.*$'                   # Include all tags
smv_branch_whitelist = r'^(dev|pages.*)$'    # Include dev branch or branches starting with pages
smv_remote_whitelist = r'^origin$'            # Include any remote
smv_released_pattern = r'^\d+\.\d+.\d+$'      # All semantically versioned releases
