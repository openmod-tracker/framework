
* ==== global settings ====
$onVerbatim
$if not set method          $setglobal method            solve
$if not set postcalc        $setglobal postcalc          1
$if not set debug           $setglobal debug             0
$if not set scenidx         $setglobal scenidx
$if not set selscen         $setglobal selscen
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

Model miso_alt /
  Eq_converter_unitsBalance
  Eq_converter_unitsFixedDecom
  Eq_converter_unitsFreeDecom
  Eq_converter_unitsUpperLimit
  Eq_converter_unitsLowerLimit
  Eq_converter_unitsFixedLimit
  Eq_storage_unitsBalance
  Eq_storage_unitsFixedDecom
  Eq_storage_unitsFreeDecom
  Eq_storage_unitsLowerLimit
  Eq_storage_unitsUpperLimit
  Eq_storage_unitsFixedLimit
  Eq_transport_linesBalance
  Eq_transport_linesFixedDecom
  Eq_transport_linesFreeDecom
  Eq_transport_linesLowerLimit
  Eq_transport_linesUpperLimit
  Eq_transport_linesFixedLimit
  
  Eq_converter_activityUpperLimit
  Eq_converter_activityLowerLimit
  Eq_converter_activityFixedLimit
  Eq_storage_levelLowerLimit
  Eq_storage_levelUpperLimit
  Eq_transport_flowAlongUpperLimit
  Eq_transport_flowAgainstUpperLimit
  Eq_transport_dcopf_cycleFlows

  Eq_sourcesink_useFixedSum
  Eq_sourcesink_useLowerSum
  Eq_sourcesink_useUpperSum

  Eq_balance_commodites
  Eq_accounting_indicatorCalc
  Eq_accounting_indicatorCalc_links
  Eq_accounting_objective  
/;



* check if the method is valid
$onVerbatim
$iftheni.method %method%==solve
$log "Solving the MISO model"
$elseifi.method %method%==resilience
$log "Solving the MISO model for resilience analysis"
$elseifi.method %method%==mga
$log "Solving the MISO model and generating alternatives (MGA)"
$elseifi.method %method%==iternodes
$log "Solving the MISO model by iteration of individual nodes"
$elseifi.method %method%==pips
$log "Building annotated gdx file for PIPS-IPM++"
$setGlobal postcalc 0
$else.method
$abort "MISO Framework: No valid method chosen"
$endif.method
$offVerbatim

* ==== include all method files ====

* if method is pips write the checkanno tool
$include %modeldir%/methods_checkanno.gms

* if method is pips generate the annotated gdx file
$include %modeldir%/methods_pips.gms

* if method is solve run the model with commercial solvers
$include %modeldir%/methods_solve.gms

* if method is resilience run the model once without and one with functionality time series
$include %modeldir%/methods_resilience.gms

* if method is mga solve the model once and afterwards maximize the distance metric of indicators
$include %modeldir%/methods_mga.gms

* if method is iternodes run the model by iterating through all nodesToCalc
$include %modeldir%/methods_iternodes.gms

* if postcalc is one write the results gdx
$include %modeldir%/methods_postcalc_dec.gms
$include %modeldir%/methods_postcalc_def.gms
$include %modeldir%/methods_postcalc_writegdx.gms
