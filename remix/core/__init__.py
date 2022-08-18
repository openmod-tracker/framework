# -*- coding: utf-8
__version__ = '0.0.0 - Release Name'


import pkg_resources

__gamscode__ = pkg_resources.resource_filename('remix.core', 'model/')


# imports go here
# import a module from a submodule and in tools import methods from the module
# allows you to do: from remix.core.tools import method
# from .tools import inheritance  # noqa: F401
# from .tools import utilities  # noqa: F401
from .api.runner import run_remix
