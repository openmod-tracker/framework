
* ==== global settings ====
$if not set DATADIR         $set DATADIR           data
$if not set METHOD          $set METHOD            solve
$if not set DEBUG           $set DEBUG             0
$if not set USE_STORAGE     $set USE_STORAGE       1
$if not set USE_TRANSPORT   $set USE_TRANSPORT     1


* ==== include modules ====
$include sets.gms

$include core_converter.gms
$include core_storage.gms
$include core_transport.gms
$include core_sourcesink.gms
$include core_balance.gms
$include core_accounting.gms

Model miso /
  M_core_converter
  M_core_storage
  M_core_transport
  M_core_sourcesink
  M_core_balance
  M_core_accounting
/;


$iftheni.method %METHOD%==solve
$include methods_solve.gms
$elseifi.method %METHOD%==pips
$include methods_pips.gms
$else.method
$abort "MISO Framework: No valid method chosen"
$endif.method