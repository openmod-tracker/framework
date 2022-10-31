from pathlib import Path
from xml.dom.minidom import NamedNodeMap
from remix.framework.api.instance import Instance
from remix.framework.schema.templates import default_dataframes
from pandas import DataFrame, read_excel, ExcelWriter
from remix.framework.tools.utilities import merge_dfs
from openpyxl import load_workbook
class ExcelInstance(Instance):
    def __init__(self, **kwargs) -> None:
        super().__init__(**kwargs)
        self.workbook_path = kwargs.get("workbook", None)
        if self.workbook_path is not None:
            self.load_workbook_data()

    def load_workbook_data(self) -> DataFrame:
        """Assuming all the input data is in the same workbook."""
        self.workbook
        pass

    def write_map_file(self, data, parent, name, extension):
        if extension == ".xlsx":
            if isinstance(data, list):
                data = merge_dfs(data)
            data = data.reset_index()
            data.to_excel(self.workbook, sheet_name=name, index=False)
        else:
            super().write_map_file(data, parent, name, extension)

    def write_parameter_file(self, data, parent, name, extension):
        if extension == ".xlsx":
            if isinstance(data, list):
                data = merge_dfs(data)
            data = data.reset_index()
            data.to_excel(self.workbook, sheet_name=name, index=False)
        else:
            super().write_parameter_file(data, parent, name, extension)

    def write_set_file(self, data, parent, name, extension):
        if extension == ".xlsx":
            pass
        else:
            super().write_set_file(data, parent, name, extension)

    def write_profile_file(self, data, parent, name, extension):
        if extension == ".xlsx":
            if isinstance(data, list):
                data = merge_dfs(data)
            data = data.reset_index()
            data.to_excel(self.workbook, sheet_name=name, index=False)
        else:
            super().write_profile_file(data, parent, name, extension)


    def write(self, inspect=False, fileformat="csv", infer=True):
        if fileformat.lower() == "excel":
            fileformat == "xlsx"
        if fileformat == "xlsx":
            if self.workbook_path is not None:
                if Path(self.workbook_path).exists():
                    workbook = load_workbook(self.workbook_path)
                    self.workbook = ExcelWriter(self.workbook_path, engine='openpyxl') 
                    self.workbook.book = workbook
                else:
                    self.workbook = ExcelWriter(self.workbook_path, engine='openpyxl') 
            else:
                workbook = load_workbook(self.datadir.join("remix.xlsx"))
                self.workbook = ExcelWriter(self.datadir.join("remix.xlsx"), engine='openpyxl') 
                self.workbook.book = workbook
        dataframes = super().write(inspect=inspect, fileformat=fileformat,infer=infer)
        if fileformat == "xlsx":
            self.workbook.close()
        return dataframes
    
    @classmethod
    def from_path(
        cls,
        path,
        parent_files=None,
        version="latest",
        name="base",
        roundts=1,
        logger=lambda x: None,
        inherit=True,
        as_lists=False,
        custom_defaults=None,
        **kwargs
    ):
        return super().from_path(path=path,parent_files=parent_files, version=version,name=name,
                                 roundts=roundts, logger=logger, inherit=inherit, as_lists=as_lists,
                                 custom_defaults=custom_defaults, index_names=True, **kwargs)