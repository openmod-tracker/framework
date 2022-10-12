# SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
# SPDX-License-Identifier: BSD-3-Clause
import pytest

def pytest_addoption(parser):
    parser.addoption("--specific", action="store", default="")
    parser.addoption("--timelimit", action="store", default="7200")
    parser.addoption("--mode", action="store", default=".")
    parser.addoption("--keep", action="store", default="0")
