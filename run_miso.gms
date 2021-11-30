
* ==== global settings ====
$if not set modeldir            $set modeldir                  %gams.workdir%/model
$if not set datadir             $set datadir                   %gams.workdir%
$if not set scendir             $set scendir                   none

$if not dexist %datadir%/%scendir% $abort "Error: Data directory %datadir%/%scendir% not found!"

* ==== data inheritance ====
$include %modeldir%/framework_data_inheritance.gms


* ==== run miso ====
$include %modeldir%/framework_miso.gms
