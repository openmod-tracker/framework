import pytest

def pytest_addoption(parser):
    parser.addoption("--specific", action="store", default=".")
    parser.addoption("--mode", action="store", default=".")