import os
from subprocess import run, PIPE

def test_storage_basic1():
    test_dir = "testing/features/storage/basic1/"
    
    # Run the model to generate the check.gdx file
    run_gams = run(['gams', 'run_miso.gms', '--datadir={}'.format(test_dir + 'data/'), '--resultdir={}'.format(test_dir), '--resultfile=check'], check=True)
    assert run_gams.returncode == 0
    
    # Check the differences between the new check.gdx and the reference file valid.gdx
    run_gdxdiff = run(['gdxdiff', 'valid.gdx', 'check.gdx'], cwd=test_dir, check=True, stdout=PIPE, universal_newlines=True)
    assert "No differences found" in run_gdxdiff.stdout
