
* ==== global settings ====
$if not set datadir         $set datadir           data
$if not set modeldir        $set modeldir          model
$if not set boundvars       $setglobal boundvars   1

$setglobal datadir %gams.workdir%/%datadir%
$setglobal modeldir %gams.workdir%/%modeldir%

$include %modeldir%/framework_miso.gms
