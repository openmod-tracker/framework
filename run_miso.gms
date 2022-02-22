
* ==== global settings ====
$if not set modeldir            $setglobal modeldir                  %gams.workdir%/model
$if not set datadir             $setglobal datadir                   %gams.workdir%
$if not set scendir             $setglobal scendir                   none

$if not dexist %datadir%/%scendir% $abort "Error: Data directory %datadir%/%scendir% not found!"

* ==== data inheritance ====
$include %modeldir%/framework_data_inheritance.gms


* ==== run miso ====
$onVerbatim
$iftheni.test_input %test%==input
$log "Testing input data, model will not be solved"
$include %modeldir%/test_input_data.gms
$else.test_input
$offVerbatim
$include %modeldir%/framework_miso.gms
$onVerbatim
$endif.test_input
$offVerbatim

