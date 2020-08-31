
* ==== global options ====

$if not set solver     $set solver            cplex
$if not set optfile    $set optfile           1
$if not set crossover  $set crossover         0
$if not set threads    $set threads           4
$if not set accuracy   $set accuracy          1e-8
$if not set postcalc   $set postcalc          0


* ==== setup optimization ====
yearsSel(years)$yearsToCalc(years) = yes;
timeModelSel(timeModel)$timeModelToCalc(timeModel) = yes;
nodesModelSel(nodesModel)$nodesModelToCalc(nodesModel) = yes;

if ((sum(nodesModelSel, 1)<40 and sum(timeModelSel, 1)<25),
   option limrow=100000, limcol=100000;
else
   option limrow=0, limcol=0, solprint=off;
);

$setenv GDXCOMPRESS 1

option LP = %solver%;
option MIP = %solver%;
option reslim = 259200;
option optcr = 1e-2;
miso.optfile = %optfile%;


* ==== configure optionfiles ====

$iftheni.solver %solver%==cplex
file opt / cplex.opt /;
put opt;
$ife %debug%=0 put "names no" /;
put "predual -1" /;
put "scaind -1" /;
put "lpmethod 4" /;
$ife %crossover%=0 put "solutiontype 2" /;
put "threads %THREADS%" /;
put "barepcomp %ACCURACY%" /;
$if set cpumask put "cpumask %cpumask%" /;
putclose;

$elseifi.solver %solver%==gurobi
file opt / gurobi.opt /;
put opt;
$ife %debug%=0 put "names no" /;
put "method 2" /;
$ife %crossover%=0 put "crossover 0" /;
put "threads %THREADS%" /;
put "barconvtol %ACCURACY%" /;
putclose;

$elseifi.solver %solver%==xpress
file opt / xpress.opt /;
put opt;
put "algorithm barrier" /;
$ife %crossover%=0 put "crossover 0" /;
put "threads %THREADS%" /;
put "optimalityTol %ACCURACY%" /;
putclose;

$elseifi.solver %solver%==convert
file opt / convert.opt /;
put opt;
put "CplexLP miso.lp" /;
put "CplexMPS miso.mps" /;
putclose;

$else.solver
$abort "No valid solver specified. Used solvers are CPLEX, Gurobi, Convert"

$endif.solver


* ==== solve the problem ====

if (opti_sense < 0,
solve miso minimizing accounting_objective using mip;
else
solve miso maximizing accounting_objective using mip;
);

Put_utility 'log' / 'Model status ' miso.modelstat:0:0;
Put_utility 'log' / 'Objectiv value ' accounting_objective.l:0:3;

$ife %postcalc% $include %modeldir%/methods_postcalc.gms
