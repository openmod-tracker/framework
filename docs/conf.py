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
root_doc = "contents"

pygments_style = "trac"
html_theme = "furo"

html_use_smartypants = True
html_last_updated_fmt = "%b %d, %Y"
html_split_index = False

html_sidebars = {
    "**": [
        "sidebar/brand.html",
        "sidebar/search.html",
        "sidebar/scroll-start.html",
        "sidebar/navigation.html",
        "sidebar/ethical-ads.html",
        "sidebar/scroll-end.html",
        "sidebar/variant-selector.html",
    ],
}
html_short_title = "%s-%s" % (project, version)
templates_path = ["_templates"]
html_static_path = ["_static"]
html_css_files = [
    "css/custom.css",
]
html_additional_pages = {"index": "index.html"}
html_theme_options = {
    "light_logo": "images/logo.png",
    "dark_logo": "images/logo.png",
    "light_css_variables": {
        "font-stack": "Roboto, sans-serif",
        "color-foreground-primary": "#666666",
        "color-foreground-secondary": "#5a5c63",
        "color-brand-primary": "#666666",
        "color-brand-content": "#3eaf7c",
        "color-sidebar-item-background--hover": "linear-gradient(90deg,var(--color-background-hover--transparent) 0%,var(--color-background-hover) var(--sidebar-item-spacing-horizontal),var(--color-background-hover) 100%)",
        "color-background-hover": "rgba(62,175,124,.1)",
        "color-sidebar-item-expander-background--hover": "var(--color-background-hover--transparent)",
    },
    "dark_css_variables": {
        "font-stack": "Roboto, sans-serif",
        "color-foreground-primary": "#ffffffcc",
        "color-foreground-secondary": "#9ca0a5",
        "color-brand-primary": "#666666",
        "color-brand-content": "#3eaf7c",
        "color-sidebar-item-background--hover": "linear-gradient(90deg,var(--color-background-hover--transparent) 0%,var(--color-background-hover) var(--sidebar-item-spacing-horizontal),var(--color-background-hover) 100%)",
        "color-background-hover": "rgba(62,175,124,.1)",
        "color-sidebar-item-expander-background--hover": "var(--color-background-hover--transparent)",
    }
}

napoleon_use_ivar = True
napoleon_use_rtype = False
napoleon_use_param = False
