#!/usr/bin/env python
# -*- encoding: utf-8 -*-

import io
from os.path import dirname
from os.path import join

from setuptools import find_namespace_packages
from setuptools import setup
import itertools


def read(*names, **kwargs):
    with io.open(
        join(dirname(__file__), *names), encoding=kwargs.get("encoding", "utf8")
    ) as fh:
        return fh.read()


INSTALL_REQUIRES = [
    "networkx",
    "numpy",
    "pandas",
    "pyyaml",
    "typer",
    "jsonschema",
    "requests",
]

DEV = [
    "coverage",
    "py",
    "pytest",
    "pytest-cov",
    "pytest-parallel",
    "black",
    "isort",
    "flake8",
]

TUTORIALS = [
    "ipykernel",
    "matplotlib",
    "basemap"
]

DOCS = [
    "myst_parser",
    "sphinx",
    "sphinx-copybutton",
    "sphinx-design",
    "sphinxcontrib.bibtex",
    "sphinx-autobuild",
    "sphinx-multiversion @ git+https://github.com/areleu/sphinx-multiversion.git",
    "pydata-sphinx-theme<=0.10.1",
    "jupytext",
    "nbconvert",
    "pandoc"
]

POLARS = ["polars"]

EXCEL = ["openpyxl"]

EXTRAS_REQUIRE = {
    "dev": DEV,
    "polars": POLARS,
    "excel": EXCEL,
    "tutorials": TUTORIALS
}

EXTRAS_REQUIRE["all"] = list(itertools.chain.from_iterable(EXTRAS_REQUIRE.values()))
EXTRAS_REQUIRE["docs"] = DOCS + TUTORIALS

setup(
    name="remix.framework",
    version="0.8.0.dev0",
    license="BSD-3-Clause",
    license_files=("LICENSE",),
    description="REMix framework",
    long_description=read("README.md"),
    long_description_content_type="text/markdown",
    author="REMix Developers",
    author_email="remix@dlr.de",
    url="https://gitlab.com/dlr-ve/esy/remix/framework",
    packages=find_namespace_packages(include=["remix.*"]),
    include_package_data=True,
    package_data={"remix.framework.model": ["**/*.gms"]},
    zip_safe=False,
    classifiers=[
        # complete classifier list: http://pypi.python.org/pypi?%3Aaction=list_classifiers
        "Development Status :: 5 - Production/Stable",
        "Intended Audience :: Developers",
        "License :: OSI Approved :: BSD License",
        "Operating System :: Unix",
        "Operating System :: POSIX",
        "Operating System :: Microsoft :: Windows",
        "Programming Language :: Python",
        "Programming Language :: Python :: 3",
        "Programming Language :: Python :: 3 :: Only",
        "Programming Language :: Python :: 3.8",
        "Programming Language :: Python :: 3.9",
        "Programming Language :: Python :: 3.10",
        "Programming Language :: Python :: Implementation :: CPython",
        "Programming Language :: Python :: Implementation :: PyPy",
        "Topic :: Utilities",
    ],
    project_urls={
        "Documentation": "https://dlr-ve.gitlab.io/esy/remix/framework/",
        "Changelog": "https://gitlab.com/dlr-ve/esy/remix/framework/-/releases",
        "Issue Tracker": "https://gitlab.com/dlr-ve/esy/remix/framework/-/issues",
    },
    keywords=[
        # eg: 'keyword1', 'keyword2', 'keyword3',
    ],
    python_requires=">=3.8",
    install_requires=INSTALL_REQUIRES,
    extras_require=EXTRAS_REQUIRE,
    entry_points={
        "console_scripts": [
            "remix = remix.framework.cli.main:program",
        ],
        "remix.plugins": [
            "run = remix.framework.cli.run:program_run",
            "transform = remix.framework.cli.transform:program_transform",
            "test = remix.framework.cli.test:program_test",
        ],
    },
)
