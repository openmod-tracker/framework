# -*- coding: utf-8
__version__ = '0.7.0 - dev'


import os

import pkg_resources

__gamscode__ = pkg_resources.resource_filename('remix.framework', 'model/')
__testingpath__ = os.path.relpath(os.path.normpath(__gamscode__ + "../../../testing/"))

# put imports of api commands to remix.framework top level
from .api.run import run_remix  # noqa: F401
