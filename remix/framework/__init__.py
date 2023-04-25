# -*- coding: utf-8
__version__ = '0.8.0 - dev'


import os

import importlib.resources


__gamscode__ = os.path.join(importlib.resources.files("remix.framework"), "model")
__testingpath__ = os.path.relpath(os.path.normpath(__gamscode__ + "../../../testing/"))
__remixhome__ = os.path.join(os.path.expanduser("~"), ".remix")
__versionhome__ = os.path.join(os.path.expanduser("~"), ".remix", __version__)

# put imports of api commands to remix.framework top level
from .api.run import run_remix  # noqa: F401
