* SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
* SPDX-License-Identifier: BSD-3-Clause

* ==== global settings ====
$onVerbatim
$if not set method          $setglobal method            solve
$if not set pathopt         $setglobal pathopt           foresight
$if not set postcalc        $setglobal postcalc          1
$if not set debug           $setglobal debug             0
$if not set scenidx         $setglobal scenidx
$if not set selscen         $setglobal selscen

$offVerbatim

$setglobal aggregateNodes          %sourcedir%/battools/aggregateNodes.gms
$setglobal aggregateAccountingMean %sourcedir%/battools/aggregateAccountingMean.gms

* ==== include modules ====
$include %sourcedir%/sets.gms
$include %sourcedir%/accounting/input.gms
$include %sourcedir%/accounting/annuities.gms

$include %sourcedir%/core/converter.gms
$include %sourcedir%/core/storage.gms
$include %sourcedir%/core/transport.gms
$include %sourcedir%/core/sourcesink.gms
$include %sourcedir%/core/balance.gms

$include %sourcedir%/accounting/equations.gms
$include %sourcedir%/optiframe.gms

Model remix /
  M_converter
  M_storage
  M_transport
  M_sourcesink
  M_balance
  M_accounting
/;


* ==== include methods  ====

* check if the method is valid
$onVerbatim
$iftheni.method %method%==solve
$log "Solving the REMix model"
$elseifi.method %method%==resilience
$log "Solving the REMix model for resilience analysis"
$elseifi.method %method%==pareto
$log "Solving the REMix model and generating a pareto front"
$elseifi.method %method%==mga
$log "Solving the REMix model and generating alternatives (MGA)"
$elseifi.method %method%==iternodes
$log "Solving the REMix model by iteration of individual nodes"
$elseifi.method %method%==pips
$log "Building annotated gdx file for PIPS-IPM++"
$setGlobal postcalc 0
$else.method
$abort "REMix: No valid method chosen"
$endif.method
$offVerbatim


* if method is pips write the checkanno tool
$include %sourcedir%/methods/checkanno.gms

* if method is pips generate the annotated gdx file
$include %sourcedir%/methods/pips.gms

* if method is solve run the model with commercial solvers
$include %sourcedir%/methods/solve.gms

* if method is resilience run the model once without and one with functionality profile
$include %sourcedir%/methods/resilience.gms

* if method is pareto solve the model once and afterwards run multiple points along the pareto front
$include %sourcedir%/methods/pareto.gms

* if method is mga solve the model once and afterwards maximize the distance metric of indicators
$include %sourcedir%/methods/mga.gms

* if method is iternodes run the model by iterating through all nodesToCalc
$include %sourcedir%/methods/iternodes.gms

* if postcalc is one write the results gdx
$include %sourcedir%/postcalc/declaration.gms
$include %sourcedir%/postcalc/definition.gms
$include %sourcedir%/postcalc/writegdx.gms
