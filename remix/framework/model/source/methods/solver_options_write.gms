* SPDX-FileCopyrightText: Copyright (c) 2023-2024 German Aerospace Center (DLR)
* SPDX-License-Identifier: BSD-3-Clause

$onVerbatim

$iftheni.solver %solver%==cplex
file opt / "%gams.optdir%cplex.opt" /;
put opt;
$ife %names%=0 put "names no" /;
$ife %rerun%=0 put "rerun no" /;
$ife %iis%>0   put "iis %iis%" /;
put "lpmethod %lpmethod%" /;
put "barorder %barorder%" /;
put "preind %preind%" /;
put "scaind %scaind%" /;
put "predual %predual%" /;
put "baralg %baralg%" /;
put "barstartalg %barstartalg%" /;
put "barepcomp %accuracy%" /;
$ife %crossover%=0 put "solutiontype 2" /;
$if set datacheck  put "datacheck %datacheck%" /;
put "startalg 4" /;
put "epgap %epgap%" /;
put "quality 1" /;
put "barcolnz %barcolnz%" /;
put "threads %threads%" /;
put "parallelmode %parallel%" /;
$if set randomseed put "randomseed %randomseed%" /;
$if set cpumask    put "cpumask %cpumask%" /;
putclose;
$endif.solver


$iftheni.solver %solver%==gurobi
file opt / "%gams.optdir%gurobi.opt" /;
put opt;
$ife %names%=0 put "names 0" /;
$ife %rerun%=1 put "rerun 1" /;
$ife %iis%>0   put "iis %iis%" /;
put "method %method%" /;
put "barorder %barorder%" /;
put "presolve %presolve%" /;
$if set predual put "predual %predual%" /;
$if set aggfill put "aggfill %aggfill%" /;
put "scaleflag %scaling%" /;
put "mipgap %epgap%" /;
$ife %crossover%=0 put "crossover 0" /;
put "threads %threads%" /;
put "barconvtol %accuracy%" /;
$if set bardense put "readparams %gams.optdir%gurobi.prm" /;
putclose;

$ifthen.bardense set bardense
file prm / "%gams.optdir%gurobi.prm" /;
put prm;
put "GURO_PAR_BARDENSETHRESH %bardense%" /;
putclose;
$endif.bardense
$endif.solver


$iftheni.solver %solver%==copt
file opt / "%gams.optdir%copt.opt" /;
put opt;
$ife %iis%>0 put "iis %iis%" /;
put "lpmethod %lpmethod%" /;
$ife %crossover%=0 put "crossover 0" /;
put "relgap %accuracy%" /;
put "barorder %barorder%" /;
put "presolve %presolve%" /;
put "scaling %scaling%" /;
put "dualize %dualize%" /;
put "barhomogeneous %barhomogeneous%" /;
put "threads %threads%" /;
putclose;
$endif.solver


$iftheni.solver %solver%==xpress
file opt / "%gams.optdir%xpress.opt" /;
put opt;
$ife %rerun%=1     put "rerun 1" /;
$ife %crossover%=0 put "crossover 0" /;
put "algorithm %algorithm%" /;
put "barorder %barorder%" /;
put "autoscaling %scaling%" /;
put "presolve %presolve%" /;
put "dualize %dualize%" /;
put "threads %threads%" /;
put "barGapStop %accuracy%" /;
put "mipRelStop %epgap%" /;
putclose;
$endif.solver


$iftheni.solver %solver%==highs
file opt / "%gams.optdir%highs.opt" /;
put opt;
put "solver = %highssolver%" /;
put "mip_feasibility_tolerance = %epgap%" /;
$ife %crossover%=0 put "run_crossover = off" /;
$ife %crossover%=1 put "run_crossover = on" /;
$ife %presolve%=0  put "presolve = off" /;
$ife %presolve%<>0 put "presolve = on" /;
put "threads = %threads%" /;
put "parallel = on" /;
putclose;
$endif.solver


$iftheni.solver %solver%==mosek
file opt / "%gams.optdir%mosek.opt" /;
put opt;
put "MSK_IPAR_OPTIMIZER %MSK_IPAR_OPTIMIZER%" /;
$ife %presolve%<>0 put  "MSK_IPAR_LOG_PRESOLVE 10" /;
put "MSK_IPAR_PRESOLVE_USE %MSK_IPAR_PRESOLVE_USE%" /;
put "MSK_IPAR_INTPNT_SCALING %MSK_IPAR_INTPNT_SCALING%" /;
$ife %crossover%=0 put  "MSK_IPAR_INTPNT_BASIS MSK_BI_NEVER" /;
put "MSK_IPAR_INTPNT_SOLVE_FORM %MSK_IPAR_INTPNT_SOLVE_FORM%" /;
$ife %iis%<>0      put "MSK_IPAR_INFEAS_REPORT_AUTO MSK_ON" /;
put "MSK_DPAR_MIO_TOL_REL_GAP %epgap%" /;
put "MSK_DPAR_INTPNT_TOL_REL_GAP %accuracy%" /;
put "MSK_IPAR_NUM_THREADS %threads%" /;
$ifi %MSK_IPAR_OPTIMIZER%==MSK_OPTIMIZER_MIXED_INT put "MSK_DPAR_MIO_REL_GAP_CONST %accuracy%" /;
$ifi %MSK_IPAR_OPTIMIZER%==MSK_OPTIMIZER_MIXED_INT put "MSK_IPAR_MIO_ROOT_OPTIMIZER MSK_OPTIMIZER_INTPNT" /;
putclose;
$endif.solver


$iftheni.solver %solver%==convert
file opt / "%gams.optdir%convert.opt" /;
put opt;
put "CplexLP %gams.optdir%%gams.filestem%.lp" /;
put "CplexMPS %gams.optdir%%gams.filestem%.mps" /;
put "Dict %gams.optdir%%gams.filestem%_dict.txt" /;
putclose;
$endif.solver


$iftheni.solver %solver%==scip
file opt / "%gams.optdir%scip.opt" /;
put opt;
put 'gams/interactive = "write prob remix.cip quit"' /;
putclose;
$endif.solver

$offVerbatim