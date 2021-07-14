
* ==== global settings ====
$if not set datadir             $set datadir                   data
$if not set modeldir            $set modeldir                  model
$if not set projectdir          $set projectdir                %gams.workdir%

$if not dexist %projectdir%/%datadir% $abort "Error: Data directory %projectdir%/%datadir% not found!"

* ==== data inheritance ====
$include %modeldir%/framework_data_inheritance.gms


* ==== run miso ====
$include %modeldir%/framework_miso.gms
