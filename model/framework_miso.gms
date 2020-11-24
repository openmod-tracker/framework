
* ==== global settings ====
$if not set method          $set method            solve
$if not set debug           $set debug             0


* ==== include framework modules ====
$include %modeldir%/framework_sets.gms

$setglobal aggregateNodes %modeldir%/bat_aggregateNodes.gms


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

*-------model with equations for resilience analysis
Model miso_resilience /
  M_core_converter_resilience
  M_core_storage
  M_core_transport_resilience
  M_core_sourcesink
  M_core_balance
  M_core_accounting
/;


$iftheni.method %method%==solve
$include %modeldir%/methods_solve.gms

$elseifi.method %method%==solve_resilience
$include %modeldir%/methods_solve_resilience.gms

$elseifi.method %method%==pips
$include %modeldir%/methods_pips.gms

$else.method
$abort "MISO Framework: No valid method chosen"

$endif.method
