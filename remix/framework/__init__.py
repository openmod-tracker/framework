# -*- coding: utf-8
"""REMix energy system optimization framework"""
__version__ = '0.9.2'


import importlib.resources
import os

__gamscode__ = os.path.join(importlib.resources.files("remix.framework"), "model")
__testingpath__ = os.path.relpath(__gamscode__ + "../../../../testing/")
__remixhome__ = os.path.join(os.path.expanduser("~"), ".remix")
__versionhome__ = os.path.join(os.path.expanduser("~"), ".remix", __version__)

# put imports of api commands to remix.framework top level
from .api.run import run_remix  # noqa: F401
