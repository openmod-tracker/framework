import pytest
from remix.framework.cli.main import program
from typer.testing import CliRunner

runner = CliRunner()
class TestMain:
    def test_main_help(self):
        result = runner.invoke(program, ["--help"])
        assert result.exit_code == 0
        for option in ["--version", "run", "test"]:
            assert option in result.stdout

    def test_main_version(self):
        result = runner.invoke(program, ["--version"])
        assert result.exit_code == 0
        assert "REMix version:" in result.stdout

    def test_test_help(self):
        result = runner.invoke(program, ["test", "--help"])
        assert result.exit_code == 0

        for option in ["--specific", "--mode", "--junitxml", "--keep", "--workers", "--timelimit"]:
            assert option in result.stdout

    def test_test_run(self):
        result = runner.invoke(program, ["test", "--specific=exact_data_and_inheritance"])
        assert result.exit_code == 0

    def test_run_help(self):
        result = runner.invoke(program, ["run", "--help"])
        assert result.exit_code == 0

        for option in ["--datadir", "--scendir", "--resultdir", "--resultfile",
                       "--lo", "--names", "--postcalc", "--roundts", "--keep"]:
            assert option in result.stdout

@pytest.mark.skip(reason="Not implemented")
class TestRun:
    pass
