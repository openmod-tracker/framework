* SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
* SPDX-License-Identifier: BSD-3-Clause

$onVerbatim
$iftheni.doInheritance not "%system.FE%"==".dmp"

$if not set roundts  $setglobal roundts   0
$if not set cache    $setglobal cache     0
$if not set format    $setglobal format   "dat"
$offVerbatim

* pandas based data inheritance reading in the dat files, merging them and writing csv files in the scrdir
$onEmbeddedCode  Python:
    from pathlib import Path

    try:
        from remix.core.tools.inheritance import main_inheritance
    except ImportError:
        from sys import path
        model_dir = Path(r'%sourcedir% '.strip()).parents[3].as_posix()
        if model_dir not in path:
            path.append(model_dir)
        from remix.core.tools.inheritance import main_inheritance



    scr_dir = Path(r'%gams.scrDir% '.strip()).as_posix()
    base_path = Path(r'%datadir% '.strip()).as_posix()
    scen_dir = Path(r'%scendir% '.strip()).as_posix()

    main_inheritance(scr_dir, base_path, scen_dir, roundts=%roundts%, cache=%cache%, fileformat="%format%", _logger=gams.printLog)

$offEmbeddedCode
;

$onVerbatim
$endif.doInheritance
$offVerbatim
