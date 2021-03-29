import os
import subprocess

def test_error():
    # This test should fail since no datadir was specified
    try:
        subprocess.check_call(['gams', 'run_miso.gms'])
        raise RuntimeError("Expected error during GAMS execution did not happen!")
    except subprocess.CalledProcessError:
        pass 

def test_ieee_dcopf():
    # This test should complete and may crash due to method_solve syntax
    try:
        subprocess.check_call(['gams', 'run_miso.gms', '--datadir=testing/ieee_dcopf'])
    except subprocess.CalledProcessError:
        raise RuntimeError("Unexpected error during GAMS execution!")
    
def test_pips_blockgen():
    # This test should complete and may crash due to method_pips syntax
    try:
        subprocess.check_call(['gams', 'run_miso.gms', '--datadir=testing/pips', '--method=pips'])
    except subprocess.CalledProcessError:
        raise RuntimeError("Unexpected error during GAMS execution!")
