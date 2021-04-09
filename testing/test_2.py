import os
import subprocess

def test_ieee_dcopf():
    # This test should complete and may crash due to method_solve syntax
    try:
        subprocess.check_call(['gams', 'run_miso.gms', '--datadir=testing/ieee_dcopf'])
    except subprocess.CalledProcessError:
        raise RuntimeError("Unexpected error during GAMS execution!")
