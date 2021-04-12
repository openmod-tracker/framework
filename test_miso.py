import os
import json
import pytest
from subprocess import run, PIPE

def pytest_generate_tests(metafunc):
    if 'testcase_path' in metafunc.fixturenames:
        test_path = './testing/'
        tc_list = []
        for sub in os.listdir(test_path):
            if os.path.isdir(test_path + sub) and not sub.startswith('_'):
                tc_list.append(test_path + sub)
        metafunc.parametrize('testcase_path', tc_list)

class ModelRun:
    def __init__(self, data_path: str):
        self.data_path = data_path
        self.miso_parameters = {"datadir" : data_path + '/data/', "resultdir": data_path, "resultfile": "check"}
        self.config_file = None
        self.trusted_result_file = None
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
                for key, val in config['miso_parameters'].items():
                    self.miso_parameters[key] = val
    def run_model(self):
        miso_call = ['gams', 'run_miso.gms'] # '--datadir={}'.format(self.data_path + '/data/'), '--resultdir={}'.format(self.data_path), '--resultfile=check'
        for key, val in self.miso_parameters.items():
            miso_call.append('--{}={}'.format(key, val))
        run_gams = run(miso_call)
        assert run_gams.returncode == 0
    def compare_results(self):
        if self.trusted_result_file is not None:
            run_gdxdiff = run(['gdxdiff', 'valid.gdx', 'check.gdx'], cwd=self.data_path, stdout=PIPE, universal_newlines=True)
            text_file = open('{}/gdiffout.txt'.format(self.data_path), "w")
            n = text_file.write(run_gdxdiff.stdout)
            text_file.close()
            assert not ("Symbol not found in file 2" in run_gdxdiff.stdout)
            assert not ("Data are different" in run_gdxdiff.stdout)


#@pytest.mark.parametrize("testcase_path", ['testing/pips', 'testing/ieee_dcopf'])
def testcase(testcase_path):
    curTC = ModelRun(testcase_path)
    curTC.exec()
