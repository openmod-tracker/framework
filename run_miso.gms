
* ==== global settings ====
$if not set THREADS    $set THREADS           4
$if not set ACCURACY   $set ACCURACY          1e-8
$if not set METHOD     $set METHOD            solve

* ==== include modules ====
$include sets.gms

$include core_converter.gms
$include core_sourcesink.gms
$include core_balance.gms
$include core_accounting.gms

Model miso /
  M_core_converter
  M_core_sourcesink
  M_core_balance
  M_core_accounting
  /;

$iftheni %METHOD%==solve
$include methods_solve.gms
$elseifi %METHOD%==pips
$include methods_annotation.gms
$else
$abort "MISO Framework: No valid method chosen"
$endif