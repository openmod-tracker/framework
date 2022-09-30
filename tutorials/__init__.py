import pathlib as pt

__root = pt.Path("." if __name__ == "__main__" else __name__).absolute()

_path_tut1 = __root / "tutorial_01"
_path_tut1_data = __root / "tutorial_01" / "data"
_path_tut2 = __root / "tutorial_01"
_path_tut2_data = __root / "tutorial_02" / "data"
_path_tut3 = __root / "tutorial_01"
_path_tut3_data = __root / "tutorial_03" / "data"
_path_tut4 = __root / "tutorial_01"
_path_tut4_data = __root / "tutorial_04" / "data"
