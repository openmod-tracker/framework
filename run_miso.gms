
* ==== global settings ====
$if not set datadir             $set datadir                   data
$if not set modeldir            $set modeldir                  model

$if not set pipsUnitBound       $setglobal pipsUnitBound       inf
$if not set pipsIndicatorBound  $setglobal pipsIndicatorBound  inf

$if not dexist %datadir% $abort "Error: Data directory %datadir% not found!"


* ==== data inheritance ====
$include %modeldir%/framework_data_inheritance.gms


* ==== run miso ====
$include %modeldir%/framework_miso.gms
