#!/usr/bin/env python
# -*- encoding: utf-8 -*-

import io
from os.path import dirname
from os.path import join

from setuptools import find_namespace_packages
from setuptools import setup


def read(*names, **kwargs):
    with io.open(join(dirname(__file__), *names), encoding=kwargs.get('encoding', 'utf8')) as fh:
        return fh.read()


setup(
    name='remix.framework',
    version='0.7.0.dev0',
    license='BSD-3-Clause',
    license_files = ('LICENSE',),
    description='REMix framework',
    long_description=read("README.md"),
    long_description_content_type='text/markdown',
    author='REMix Developers',
    author_email='remix@dlr.de',
    url='https://gitlab.com/remix/framework',
    packages=find_namespace_packages(include=['remix*']),
    include_package_data=True,
    package_data={'remix': ['model/*.gms']},
    zip_safe=False,
    classifiers=[
        # complete classifier list: http://pypi.python.org/pypi?%3Aaction=list_classifiers
        'Development Status :: 5 - Production/Stable',
        'Intended Audience :: Developers',
        'License :: OSI Approved :: BSD License',
        'Operating System :: Unix',
        'Operating System :: POSIX',
        'Operating System :: Microsoft :: Windows',
        'Programming Language :: Python',
        'Programming Language :: Python :: 3',
        'Programming Language :: Python :: 3 :: Only',
        'Programming Language :: Python :: 3.8',
        'Programming Language :: Python :: 3.9',
        'Programming Language :: Python :: 3.10',
        'Programming Language :: Python :: Implementation :: CPython',
        'Programming Language :: Python :: Implementation :: PyPy',
        'Topic :: Utilities',
    ],
    project_urls={
        'Documentation': 'https://framework.readthedocs.io/',
        'Changelog': 'https://framework.readthedocs.io/en/latest/changelog.html',
        'Issue Tracker': 'https://gitlab.com/remix/framework/issues',
    },
    keywords=[
        # eg: 'keyword1', 'keyword2', 'keyword3',
    ],
    python_requires='>=3.8',
    install_requires=[
        'jsonschema',
        'networkx',
        'numpy',
        'pandas',
        'pyyaml',
        'requests',
        'typer',
    ],
    extras_require={
        'dev': [
            'black',
            'coverage',
            'flake8',
            'isort',
            'pytest<=7.1.3',
            'pytest-cov',
            'pytest-parallel',
        ],
        'docs': [
            'myst_parser',
            'sphinx',
            'sphinx-copybutton',
            'sphinx-design',
            'sphinxcontrib.bibtex',
            'sphinx-autobuild',
            'sphinx-multiversion @ git+https://github.com/areleu/sphinx-multiversion.git',
            'pydata-sphinx-theme<=0.10.1',
            'jupytext',
            'nbconvert',
            'Pillow',
            'pandoc'

        ],
        'tutorials': [
            'ipykernel',
            'matplotlib',
            'basemap'

        ],
    },
    entry_points={
        'console_scripts': [
            'remix = remix.framework.cli.main:program',
        ],
        'remix.plugins': [
            'run = remix.framework.cli.run:program_run',
            'test = remix.framework.cli.test:program_test',
        ],
    },
)
