import os
import json
import pytest
from subprocess import run, PIPE

def pytest_generate_tests(metafunc):
    if 'testcase_path' in metafunc.fixturenames:
        test_path = './testing/instances/'
        tc_list = [os.path.join(root, cur_dir)
             for root, dirs, files in os.walk(test_path)
             for cur_dir in dirs
             if not (cur_dir.startswith('_') or cur_dir == 'data') and os.path.isdir(os.path.join(root, cur_dir, 'data'))]
        metafunc.parametrize('testcase_path', tc_list)

class ModelRun:
    def __init__(self, data_path: str):
        self.data_path = data_path
        self.miso_parameters = {"datadir" : data_path + '/data/', "resultdir": data_path, "resultfile": "check"}
        self.config_file = None
        self.trusted_result_file = None
        self.run_error = None
        self.symbol_error = None
        self.data_error = None
    def exec(self):
        self.check_files()
        self.read_cfg()
        self.run_model()
        self.compare_results()
    def check_files(self):
        dat_ctr = 0
        for file in os.listdir(self.data_path):
            if file == 'config.json':
                self.config_file = 'config.json'
            if file == 'valid.gdx':
                self.trusted_result_file = 'valid.gdx'
            for dat_file in os.listdir(self.data_path + '/data'):
                if dat_file.endswith('.dat'):
                    dat_ctr += 1
        if dat_ctr < 5:
            raise RuntimeError("Suspiciously few .dat files!")
    def read_cfg(self):
        if self.config_file is not None:
            with open(self.data_path + '/' + self.config_file) as json_file:
                config = json.load(json_file)
                # read runtime parameters
                global_keys = list(config.keys());
                if 'miso_parameters' in global_keys:
                    for key, val in config['miso_parameters'].items():
                        self.miso_parameters[key] = val
                if 'error_messages' in global_keys:
                    error_keys = list(config['error_messages'].keys())
                    if 'run' in error_keys:
                        self.run_error = config['error_messages']['run']
                    if 'symbol' in error_keys:
                        self.run_error = config['error_messages']['symbol']
                    if 'data' in error_keys:
                        self.run_error = config['error_messages']['data']
    def run_model(self):
        miso_call = ['gams', 'run_miso.gms']
        for key, val in self.miso_parameters.items():
            miso_call.append('--{}={}'.format(key, val))
        run_gams = run(miso_call)
        if self.run_error is None:
            assert run_gams.returncode == 0, "\n#### FAILED TO EXECUTE ####"
        else:
            assert run_gams.returncode == 0, "\n#### FAILED TO EXECUTE ####\n# Possible causes:\n%s"%('# ' + self.run_error)
    def compare_results(self):
        if self.trusted_result_file is not None:
            run_gdxdiff = run(['gdxdiff', 'valid.gdx', 'check.gdx'], cwd=self.data_path, stdout=PIPE, universal_newlines=True)
            text_file = open('{}/gdiffout.txt'.format(self.data_path), "w")
            n = text_file.write(run_gdxdiff.stdout)
            text_file.close()
            if self.symbol_error is None:
                assert not ("Symbol not found in file 2" in run_gdxdiff.stdout), "\n#### RESULT IS MISSING SYMBOLS ####"
            else:
                assert not ("Symbol not found in file 2" in run_gdxdiff.stdout), "\n#### RESULT IS MISSING SYMBOLS ####\n# Possible causes:\n%s"%('# ' + self.symbol_error)
            
            if self.data_error is None:
                assert not ("Symbol not found in file 2" in run_gdxdiff.stdout), "\n#### RESULT DATA IS DIFFERENT ####"
            else:
                assert not ("Symbol not found in file 2" in run_gdxdiff.stdout), "\n#### RESULT DATA IS DIFFERENT ####\n# Possible causes:\n%s"%('# ' + self.data_error)

#@pytest.mark.parametrize("testcase_path", ['testing/instances/pips', 'testing/instances/ieee_dcopf'])
def testcase(testcase_path):
    curTC = ModelRun(testcase_path)
    curTC.exec()
