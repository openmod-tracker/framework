import os
import subprocess

def test_pips_blockgen():
    # This test should complete and may crash due to method_pips syntax
    try:
        subprocess.check_call(['gams', 'run_miso.gms', '--datadir=testing/pips', '--method=pips'])
    except subprocess.CalledProcessError:
        raise RuntimeError("Unexpected error during GAMS execution!")
