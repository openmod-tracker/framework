
* ==== global settings ====
$if not set datadir         $set datadir               data_yssp_disp
$if not set modeldir        $set modeldir              model

$if not set upperBound      $setglobal upperBound      inf
$if not set upperIndicator  $setglobal upperIndicator  inf

$setglobal datadir %gams.workdir%/%datadir%
$setglobal modeldir %gams.workdir%/%modeldir%

$include %modeldir%/framework_miso.gms
