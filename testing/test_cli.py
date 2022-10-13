import pytest
from remix.framework.cli.main import program
from typer.testing import CliRunner

runner = CliRunner()
class TestMain:
    def test_program(temporary_dat_files):
        result = runner.invoke(program, ["run", "--help"])
        assert result.exit_code == 0
        assert "Hello Camila" in result.stdout
        assert "Let's have a coffee in Berlin" in result.stdout
@pytest.mark.skip(reason="Not implemented")
class TestRun:
    pass
