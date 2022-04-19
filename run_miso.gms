// SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
// SPDX-License-Identifier: BSD-3-Clause

* ==== global settings ====
$if not set modeldir            $setglobal modeldir                  %gams.workdir%/model
$if not set datadir             $setglobal datadir                   %gams.workdir%
$if not set scendir             $setglobal scendir                   none

$if not dexist %datadir%/%scendir% $abort "Error: Data directory %datadir%/%scendir% not found!"

* ==== data inheritance ====
$include %modeldir%/framework_data_inheritance.gms


* ==== run miso ====
$onVerbatim
$iftheni.test_inputdata %test%==inputdata
$log "Testing input data, model will not be solved"
$include %modeldir%/test_inputdata.gms
$else.test_inputdata
$offVerbatim
$include %modeldir%/framework_miso.gms
$onVerbatim
$endif.test_inputdata
$offVerbatim

