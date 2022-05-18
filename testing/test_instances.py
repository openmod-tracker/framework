# SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
# SPDX-License-Identifier: BSD-3-Clause

import os
import yaml
import pytest
import re
import sys
import time
from subprocess import run, PIPE

def pytest_generate_tests(metafunc):
    if 'testcase_path' in metafunc.fixturenames:
        test_path = './testing/instances/'
        tc_list = [os.path.join(root, cur_dir)
             for root, dirs, files in os.walk(test_path)
             for cur_dir in dirs
             if not (cur_dir.startswith('_') or cur_dir == 'data') and os.path.isdir(os.path.join(root, cur_dir, 'data'))]
        criterion = metafunc.config.getoption("--specific")
        mode = metafunc.config.getoption("--mode")
        if mode == '.' or mode == 'solve':
            mode = 'solve'
            f = open('./metrics.txt', 'w')
            f.write('# TYPE runtime gauge\n')
            f.close()
        tc_list_selected = []
        for tc in tc_list:
            if tc.find(criterion) > -1:
                tc_list_selected.append(tc)
        metafunc.parametrize('testcase_path', tc_list_selected)
        metafunc.parametrize('mode', [mode])

class ModelRun:
    def __init__(self, data_path: str, mode: str):
        self.data_path = data_path
        self.mode = mode
        self.miso_parameters = {"datadir" : data_path, \
                                "scendir" : "data/", \
                                "resultdir": data_path, \
                                "logfile": data_path + "/run_miso.log", \
                                "output": data_path + "/run_miso.lst", \
                                "optdir": data_path, \
                                "resultfile": "check"}
        self.gdxdiff_parameters = {}
        self.check_symbols = []
        self.config_file = None
        self.trusted_result_file = None
        self.run_error = ''
        self.symbol_error = ''
        self.data_error = ''
        self.metrics = {}

    def exec(self):
        self.check_files()
        self.read_cfg()
        if self.mode == 'solve':
            self.run_model()
            self.compare_results()
        if self.mode == 'metrics':
            self.compare_metrics()

    def compare_metrics(self):
        file = open('./metrics.txt', 'r')
        all_metrics = file.readlines()
        file.close()
        assert len(all_metrics) > 0
        for metric, metric_requirement in self.metrics.items():
            metric_found = False
            for cur_metric in all_metrics:
                if cur_metric.find(metric) == 0 and cur_metric.find('{{tc="{}"}}'.format(self.data_path)) == len(metric):
                    metric_found = True
                    space_pos = cur_metric.find(' ')
                    recorded_metric_val = cur_metric[space_pos+1:-1]
                    comp_op = 'eq'
                    try:
                        recorded_metric_val = float(recorded_metric_val)
                    except:
                        raise Exception("Metric value {} in metrics.txt cannot be converted to float.".format(recorded_metric_val))
                    try:
                        metric_requirement = float(metric_requirement)
                    except:
                        try:
                            comp_op = metric_requirement[:1]
                            metric_requirement = float(metric_requirement[1:])
                        except:
                            try:
                                comp_op = metric_requirement[:2]
                                metric_requirement = float(metric_requirement[2:])
                            except:
                                raise Exception("Could not translate {} into valid metric criterion".format(metric_requirement))

                    if comp_op in ['eq', '=', '==']:
                        assert recorded_metric_val == metric_requirement
                    if comp_op in ['<=', 'le']:
                        assert recorded_metric_val <= metric_requirement
                    if comp_op in ['<', 'lt', 'l']:
                        assert recorded_metric_val < metric_requirement
                    if comp_op in ['>=', 'ge']:
                        assert recorded_metric_val >= metric_requirement
                    if comp_op in ['>', 'gt', 'g']:
                        assert recorded_metric_val > metric_requirement
            if not metric_found:
                raise Exception('Could not find {}{{tc="{}"}} in metrics.txt. Therefore, the conditions imposed by the testcase configuration could not be checked.'.format(metric, self.data_path))

    def check_files(self):
        dat_ctr = 0
        for file in os.listdir(self.data_path):
            if file == 'config.yaml':
                self.config_file = 'config.yaml'
            if file == 'valid.gdx':
                self.trusted_result_file = 'valid.gdx'
        for dat_file in os.listdir(self.data_path + '/data'):
            if dat_file.endswith('.dat'):
                dat_ctr += 1
        if dat_ctr < 5:
            raise RuntimeError("Suspiciously few .dat files!")
            
    def read_cfg(self):
        cfg_files = ['./testing/testing_global.yaml']
        if self.config_file is not None:
            cfg_files.append(self.data_path + '/' + self.config_file)
        for cfg_file in cfg_files:
            with open(cfg_file) as cur_file:
                config = yaml.safe_load(cur_file)
                # read runtime parameters
                global_keys = list(config.keys());
                if 'miso_parameters' in global_keys:
                    if config['miso_parameters'] is not None:
                        for key, val in config['miso_parameters'].items():
                            self.miso_parameters[key] = val
                if 'gdxdiff_parameters' in global_keys:
                    if config['gdxdiff_parameters'] is not None:
                        for key, val in config['gdxdiff_parameters'].items():
                            self.gdxdiff_parameters[key] = val
                if 'error_messages' in global_keys:
                    if config['error_messages'] is not None:
                        error_keys = list(config['error_messages'].keys())
                        if 'run' in error_keys:
                            self.run_error = config['error_messages']['run']
                        if 'symbol' in error_keys:
                            self.run_error = config['error_messages']['symbol']
                        if 'data' in error_keys:
                            self.run_error = config['error_messages']['data']
                if 'check_symbols' in global_keys:
                    self.check_symbols += config['check_symbols']
                    self.check_symbols = list(set(self.check_symbols))
                if 'skip_symbols' in global_keys:
                    self.check_symbols = list(set(self.check_symbols) - set(config['skip_symbols']))
                if 'metrics' in global_keys:
                    if config['metrics'] is not None:
                        for key, val in config['metrics'].items():
                            self.metrics[key] = val

    def run_model(self):
        miso_call = ['gams', 'run_miso.gms', 'lo=4']
        for key, val in self.miso_parameters.items():
            if key in ["optdir", "logfile", "output"]:
                miso_call.append('{}={}'.format(key, val))
            else:
                miso_call.append('--{}={}'.format(key, val))
        start_time = time.time()
        run_gams = run(miso_call)
        run_time = time.time() - start_time
        f = open('./metrics.txt', 'a')
        f.write('runtime{{tc="{}"}} {:1.3f}\n'.format(self.data_path, run_time))
        f.close()
        assert run_gams.returncode == 0, "\n## Failed to run model\n{}".format(self.run_error)
            
    def compare_results(self):
        if self.trusted_result_file is not None:
            gdxdiff_call = ['gdxdiff', 'valid.gdx', 'check.gdx']
            for key, val in self.gdxdiff_parameters.items():
                gdxdiff_call.append('{}={}'.format(key, val))
            run_gdxdiff = run(gdxdiff_call, cwd=self.data_path, stdout=PIPE, universal_newlines=True)
            text_file = open('{}/gdiffout.txt'.format(self.data_path), "w")
            n = text_file.write(run_gdxdiff.stdout)
            text_file.close()
            error_list = []
            
            lines = run_gdxdiff.stdout.split('\n')
            lines = [line.rstrip('\r').lstrip(' ') for line in lines]
            for line in lines:
                relevant_symbol = False
                error_cause = None
                error_in_symbol = ("Symbol not found in file 2" in line)
                error_in_data = ("Data are different" in line)
                for symbol in self.check_symbols:
                    matcher = re.compile('^{} '.format(symbol))
                    re_result = matcher.match(line)
                    cur_sym_relevant = re_result is not None
                    relevant_symbol = cur_sym_relevant or relevant_symbol
                    if cur_sym_relevant:
                        error_cause = symbol
                if relevant_symbol and error_in_symbol:
                    error_list.append('\n' + error_cause + ' is missing: ' + line)
                if relevant_symbol and error_in_data:
                    error_list.append('\n' + error_cause + ' contains wrong data: ' + line)
            
            error_report = ''
            for err in error_list:
                error_report += err
            
            assert len(error_list) == 0, '\n## Data comparison failed' + error_report

#@pytest.mark.parametrize("testcase_path", ['testing/instances/pips', 'testing/instances/ieee_dcopf'])
def testcase(testcase_path, mode):
#    record_xml_attribute("assertions", "REQ-1234")
    curTC = ModelRun(testcase_path, mode)
    curTC.exec()
