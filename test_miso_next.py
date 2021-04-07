import os
import subprocess
import json
import pytest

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
        self.method = None
        self.config_file = None
        self.result_file = None
    def exec(self):
        self.check_files()
        self.read_cfg()
        self.run_model()
    def check_files(self):
        dat_ctr = 0
        for file in os.listdir(self.data_path):
            if file == 'config.json':
                self.config_file = self.data_path + '/config.json'
            if file.endswith('.dat'):
                dat_ctr += 1
            if file == 'result.gdx':
                self.result_file = self.data_path + '/result.gdx'
        if dat_ctr < 5:
            raise RuntimeError("Suspiciously few .dat files!")
    def read_cfg(self):
        if self.config_file is not None:
            with open(self.config_file) as json_file:
                config = json.load(json_file)
                try:
                    self.method = config['optimizer']['method']
                    print('# TestCase {} uses method {}'.format(self.data_path, self.method))
                except:
                    print('# TestCase {} does not specify a method argument'.format(self.data_path))
    def run_model(self):
        try:
            if self.method is None:
                subprocess.check_call(['gams', 'run_miso.gms', '--datadir={}'.format(self.data_path)])
            else:
                subprocess.check_call(['gams', 'run_miso.gms', '--datadir={}'.format(self.data_path), '--method={}'.format(self.method)])
        except subprocess.CalledProcessError:
            raise RuntimeError("Unexpected error during GAMS execution!")
    def compare_results(self):
        return 0

#@pytest.mark.parametrize("testcase_path", ['testing/pips', 'testing/ieee_dcopf'])
def testcase(testcase_path):
    curTC = ModelRun(testcase_path)
    curTC.exec()
