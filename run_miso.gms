
* ==== global settings ====
$if not set DATADIR    $set DATADIR           data
$if not set METHOD     $set METHOD            solve
$if not set DEBUG      $set DEBUG             0


* ==== include modules ====
$include sets.gms

$include core_converter.gms
*$include core_storage.gms
*$include core_transport.gms
$include core_sourcesink.gms
$include core_balance.gms
$include core_accounting.gms

Model miso /
  M_core_converter
*  M_core_storage
*  M_core_transport
  M_core_sourcesink
  M_core_balance
  M_core_accounting
/;


$iftheni %METHOD%==solve
$include methods_solve.gms
$elseifi %METHOD%==pips
$include methods_pips.gms
$else
$abort "MISO Framework: No valid method chosen"
$endif