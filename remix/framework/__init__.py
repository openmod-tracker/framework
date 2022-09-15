# -*- coding: utf-8
__version__ = '0.0.0 - Release Name'


import pkg_resources
import os

__gamscode__ = pkg_resources.resource_filename('remix.framework', 'model/')
__testingpath__ = os.path.relpath(os.path.normpath(__gamscode__ + "../../../testing/"))

# put imports of api commands to remix.framework top level
from .api.run import run_remix  # noqa: F401
