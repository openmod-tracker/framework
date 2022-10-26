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
root_doc = "contents"

pygments_style = "trac"
html_theme = "pydata_sphinx_theme"

smartquotes = False
html_last_updated_fmt = "%b %d, %Y"
html_split_index = False

#html_sidebars = {
#    "**": [
#        "sidebar/brand.html",
#        "versioning.html",
#        "sidebar/search.html",
#        "sidebar/scroll-start.html",
#        "sidebar/navigation.html",
#        "sidebar/ethical-ads.html",
#        "sidebar/scroll-end.html",
#        "sidebar/variant-selector.html",
#    ],
#}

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
# These variables "Deactivate" dark mode. I would keep it like that until we add double images for dark mode and light mode, If you want to activate it back just delete the lower config and uncomment the above config.
    # 'dark_css_variables': {
        # "font-stack": "Roboto, sans-serif",
        # 'color-problematic': '#b30000',

        # # Base Colors
        # "color-foreground-primary": "#666666",
        # "color-foreground-secondary": "#5a5c63",
        # 'color-foreground-muted': '#646776', # for muted text
        # 'color-foreground-border': '#878787', # for content borders

        # 'color-background-primary': 'white', # for content
        # 'color-background-secondary': '#f8f9fb', # for navigation + ToC
        # "color-background-hover": "rgba(62,175,124,.1)",
        # 'color-background-hover--transparent': '#efeff400',
        # 'color-background-border': '#eeebee', # for UI borders
        # 'color-background-item': '#ccc', # for "background" items (eg: copybutton)
        # "color-sidebar-item-expander-background--hover": "var(--color-background-hover--transparent)",

        # # Announcements
        # 'color-announcement-background': '#000000dd',
        # 'color-announcement-text': '#eeebee',

        # # Brand colors
        # "color-brand-primary": "#666666",
        # "color-brand-content": "#3eaf7c",

        # # Highlighted text (search)
        # 'color-highlighted-background': '#ddeeff',

        # # GUI Labels
        # 'color-guilabel-background': '#ddeeff80',
        # 'color-guilabel-border': '#bedaf580',

        # # API documentation
        # 'color-api-keyword': 'var(--color-foreground-secondary)',
        # 'color-highlight-on-target': '#ffffcc',

        # # Admonitions
        # 'color-admonition-background': 'transparent',

        # # Cards
        # 'color-card-border': 'var(--color-background-secondary)',
        # 'color-card-background': 'transparent',
        # 'color-card-marginals-background': 'var(--color-background-hover)',

        # # Code blocks
        # 'color-code-foreground': 'black',
        # 'color-code-background': '#f8f9fb',
    # }
}

napoleon_use_ivar = True
napoleon_use_rtype = False
napoleon_use_param = False

# sphinx_multiversion config
smv_tag_whitelist = None # Whitelist pattern for tags (set to None to ignore all tags)
smv_branch_whitelist = r'^(dev|docs-test)$' # Whitelist pattern for branches (set to None to ignore all branches)
smv_remote_whitelist = None # Whitelist pattern for remotes (set to None to use local branches only)
smv_released_pattern = r'^tags/.*$' # Pattern for released versions
smv_outputdir_format = '{ref.name}' # Format for versioned output directories inside the build directory
smv_prefer_remote_refs = False # Determines whether remote or local git branches/tags are preferred if their output dirs conflict


