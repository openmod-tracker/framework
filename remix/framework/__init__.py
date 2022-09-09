# -*- coding: utf-8
__version__ = "0.0.0 - Release Name"


import pkg_resources

__gamscode__ = pkg_resources.resource_filename("remix.framework", "model/")


# put imports of api commands to remix.framework top level
from .api.run import run_remix  # noqa: F401
