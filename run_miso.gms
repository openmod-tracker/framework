
* ==== global settings ====
$if not set modeldir            $set modeldir                  %gams.workdir%/model
$if not set datadir             $set datadir                   %gams.workdir%
$if not set scendir             $set scendir                   none

$if not dexist %datadir%/%scendir% $abort "Error: Data directory %datadir%/%scendir% not found!"

* ==== data inheritance ====
$include %modeldir%/framework_data_inheritance.gms


* ==== run miso ====
$onVerbatim
$iftheni.method %method%==inheritance
$log "Inheritance run, model will not be solved"
$include %modeldir%/method_inheritance.gms
$else.method
$include %modeldir%/framework_miso.gms
$endif.method
$offVerbatim

