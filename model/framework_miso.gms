// SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
// SPDX-License-Identifier: BSD-3-Clause


* ==== global settings ====
$onVerbatim
$if not set method          $setglobal method            solve
$if not set pathopt         $setglobal pathopt           foresight
$if not set postcalc        $setglobal postcalc          1
$if not set debug           $setglobal debug             0
$if not set scenidx         $setglobal scenidx
$if not set selscen         $setglobal selscen

$offVerbatim

$setglobal aggregateNodes          %modeldir%/bat_aggregateNodes.gms
$setglobal aggregateAccountingMean %modeldir%/bat_aggregateAccountingMean.gms

* ==== include framework modules ====
$include %modeldir%/framework_sets.gms

$include %modeldir%/core_accounting_input.gms
$include %modeldir%/core_accounting_annuities.gms
$include %modeldir%/core_converter.gms
$include %modeldir%/core_storage.gms
$include %modeldir%/core_transport.gms
$include %modeldir%/core_sourcesink.gms
$include %modeldir%/core_balance.gms
$include %modeldir%/core_accounting_equations.gms

$include %modeldir%/framework_optiframe.gms

Model miso /
  M_core_converter
  M_core_storage
  M_core_transport
  M_core_sourcesink
  M_core_balance
  M_core_accounting
/;


* ==== include all method files ====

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
