from pathlib import Path
from remix.framework.api.instance import Instance
from remix.framework.schema.templates import default_dataframes
from pandas import DataFrame, read_excel, ExcelWriter
from remix.framework.tools.utilities import merge_dfs
from openpyxl import load_workbook
class ExcelInstance(Instance):
    def __init__(self, **kwargs) -> None:
        super().__init__(**kwargs)
        _workbook_path = kwargs.get("workbook", None)
        if _workbook_path is not None:
            if Path(_workbook_path).exists():
                workbook = load_workbook(_workbook_path)
                self.workbook = ExcelWriter(_workbook_path, engine='openpyxl') 
                self.workbook.book = workbook
            else:
                self.workbook = ExcelWriter(_workbook_path, engine='openpyxl') 
        else:
            self.workbook = None

    def load_workbook_data(self, sheet_name: str) -> DataFrame:
        """Assuming all the input data is in the same workbook."""
        self.workbook
        pass

    def write_map_file(self, data, parent, name, extension):
        if extension == ".xlsx":
            filename = name + extension
            if isinstance(data, list):
                data = merge_dfs(data)
            data.to_excel(name)
        else:
            super().write_map_file(data, parent, name, extension)

    def write_parameter_file(self, data, parent, name, extension):
        if extension == ".xlsx":
            filename = name + extension
            if isinstance(data, list):
                data = merge_dfs(data)
            data.to_excel(name)
        else:
            super().write_parameter_file(data, parent, name, extension)

    def write_set_file(self, data, parent, name, extension):
        if extension == ".xlsx":
            pass
        else:
            super().write_set_file(data, parent, name, extension)

    def write_profile_file(self, data, parent, name, extension):
        if extension == ".xlsx":
            pass
        else:
            super().write_profile_file(data, parent, name, extension)


    def write(self, inspect=False, fileformat="csv", infer=True):
        if fileformat.lower() == "excel":
            fileformat == "xlsx"
        if fileformat == "xlsx":
            if self.workbook is None:
                workbook = load_workbook(self.datadir.join("remix.xlsx"))
                self.workbook = ExcelWriter(self.datadir.join("remix.xlsx"), engine='openpyxl') 
                self.workbook.book = workbook
        dataframes = super().write(inspect=inspect, fileformat=fileformat,infer=infer)
        return dataframes