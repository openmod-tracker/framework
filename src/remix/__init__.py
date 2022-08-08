# -*- coding: utf-8
__version__ = '0.0.0 - Release Name'


import os


__remixpath__ = os.path.realpath(__file__).strip("__init__.py")


# imports go here
# import a module from a submodule and in tools import methods from the module
# allows you to do: from remix.tools import method
from .tools import utilities  # noqa: F401
