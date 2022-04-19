// SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
// SPDX-License-Identifier: BSD-3-Clause


$onVerbatim
$if not set resultdir        $set resultdir               %gams.workdir%/results
$if not set resultfile       $set resultfile              miso
$offVerbatim

$offListing
$onEmpty

table largenumbers_ts(*,*,*)
$onDelim
$if exist %gams.scrDir%/largenumbers_timeseries.csv $include %gams.scrDir%/largenumbers_timeseries.csv
$offDelim
;

table movingdecimals_ts(*,*,*)
$onDelim
$if exist %gams.scrDir%/movingdecimals_timeseries.csv $include %gams.scrDir%/movingdecimals_timeseries.csv
$offDelim
;

table normal_parameter(*,*,*)
$onDelim
$if exist %gams.scrDir%/normal_parameter.csv $include %gams.scrDir%/normal_parameter.csv
$offDelim
;

table onlydecimal_ts(*,*,*)
$onDelim
$if exist %gams.scrDir%/onlydecimal_timeseries.csv $include %gams.scrDir%/onlydecimal_timeseries.csv
$offDelim
;

table onlyintegers_ts(*,*,*)
$onDelim
$if exist %gams.scrDir%/onlyintegers_timeseries.csv $include %gams.scrDir%/onlyintegers_timeseries.csv
$offDelim
;

table zerotails_ts(*,*,*)
$onDelim
$if exist %gams.scrDir%/zerotails_timeseries.csv $include %gams.scrDir%/zerotails_timeseries.csv
$offDelim
;

$offEmpty
$onListing

$onVerbatim
execute_unload "%resultdir%/%resultfile%.gdx"
    largenumbers_ts,
    movingdecimals_ts,
    normal_parameter,
    onlydecimal_ts,
    onlyintegers_ts,
    zerotails_ts;
$offVerbatim