
* ==== global settings ====
$if not set datadir         $set datadir               data
$if not set modeldir        $set modeldir              model

$if not set upperBound      $setglobal upperBound      inf
$if not set upperIndicator  $setglobal upperIndicator  inf

$setglobal datadir %gams.workdir%/%datadir%
$setglobal modeldir %gams.workdir%/%modeldir%

$if not dexist %datadir% $abort "Error: Data directory %datadir% not found!"

$include %modeldir%/framework_miso.gms
