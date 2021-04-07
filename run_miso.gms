
* ==== global settings ====
$if not set datadir         $set datadir               data_yssp_disp
$if not set modeldir        $set modeldir              model

$if not set pipsUnitBound      $setglobal pipsUnitBound      inf
$if not set upperIndicator  $setglobal upperIndicator  inf

$if not dexist %datadir% $abort "Error: Data directory %datadir% not found!"


* ==== data inheritance ====
$include %modeldir%/framework_data_inheritance.gms


* ==== run miso ====
$include %modeldir%/framework_miso.gms
