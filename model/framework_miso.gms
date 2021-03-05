
* ==== global settings ====
$onVerbatim
$if not set method          $set method            solve
$if not set debug           $set debug             0
$offVerbatim

$setglobal aggregateNodes %modeldir%/bat_aggregateNodes.gms


* ==== include framework modules ====
$include %modeldir%/framework_sets.gms


* ==== include core modules ====
$include %modeldir%/core_converter.gms
$include %modeldir%/core_storage.gms
$include %modeldir%/core_transport.gms
$include %modeldir%/core_sourcesink.gms
$include %modeldir%/core_balance.gms
$include %modeldir%/core_accounting.gms


Model miso /
  M_core_converter
  M_core_storage
  M_core_transport
  M_core_sourcesink
  M_core_balance
  M_core_accounting
/;

$onVerbatim
$iftheni.method %method%==solve
$offVerbatim
$include %modeldir%/methods_solve.gms

$onVerbatim
$elseifi.method %method%==pips
$offVerbatim
$include %modeldir%/methods_pips.gms

$onVerbatim
$else.method
$abort "MISO Framework: No valid method chosen"

$endif.method
$offVerbatim