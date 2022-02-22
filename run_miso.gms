
* ==== global settings ====
$if not set modeldir            $setglobal modeldir                  %gams.workdir%/model
$if not set datadir             $setglobal datadir                   %gams.workdir%
$if not set scendir             $setglobal scendir                   none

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

