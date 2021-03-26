import os

def test_ieee_dcopf():
    os.system('cmd /k "gams run_miso.gms --datadir=testing/ieee_dcopf"')
    
def test_pips_blockgen():
    os.system('cmd /k "gams run_miso.gms --datadir=testing/pips --method=pips"')