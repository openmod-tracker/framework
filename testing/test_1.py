import os
import subprocess

def test_error():
    # This test should fail since no datadir was specified
    try:
        subprocess.check_call(['gams', 'run_miso.gms'])
        raise RuntimeError("Expected error during GAMS execution did not happen!")
    except subprocess.CalledProcessError:
        pass 
