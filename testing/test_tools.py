import os
from pathlib import Path

import pytest

from remix.framework import __testingpath__
from remix.framework.tools.inheritance import main_inheritance


class TestInheritance:
    def test_main_inheritance(self, tmp_path_factory):

        scr_dir = tmp_path_factory.mktemp("tmp")
        base_path = os.path.join(__testingpath__, "instances", "minimal_lp", "data")
        scen_dir = "."

        main_inheritance(scr_dir, base_path, scen_dir, roundts=1, _logger=print)
        assert len(list(Path(scr_dir).iterdir())) == 38



@pytest.mark.skip(reason="Not implemented")
class TestMGA:
    def test_int_sin_m():
        raise NotImplementedError

    def test_primes():
        raise NotImplementedError

    def test_inverse_increaing():
        raise NotImplementedError

    def test_uniform_hypersphere():
        raise NotImplementedError


@pytest.mark.skip(reason="Not implemented")
class TestTransport:
    def test_build_cmat():
        raise NotImplementedError


@pytest.mark.skip(reason="Not implemented")
class TestUtilities:
    def test_merge_dfs():
        raise NotImplementedError

    def test_concat_ts():
        raise NotImplementedError

    def test_read_dat():
        raise NotImplementedError

    def test_to_dat():
        raise NotImplementedError

    def test_get_limited_df():
        raise NotImplementedError

    def test_read_csv():
        raise NotImplementedError

    def test_read_file():
        raise NotImplementedError

    def test_read_timeseries_range():
        raise NotImplementedError

    def test_read_remix_gdx_all():
        raise NotImplementedError

    def test_read_remix_gdx_symbol():
        raise NotImplementedError
