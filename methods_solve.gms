
* ==== global options ====
$if not set THREADS    $set THREADS           4
$if not set ACCURACY   $set ACCURACY          1e-5

* ==== setup optimization ====
yearsSel(years)$yearsToCalc(years) = yes;
timeModelSel(timeModel)$timeModelToCalc(timeModel) = yes;
nodesModelSel(nodesModel)$nodesModelToCalc(nodesModel) = yes;

*if (sum(nodesModelSel, 1)>10 or sum(timeModelSel, 1)>50,
*   option limrow=0, limcol=0, solprint=off;
*else
   option limrow=100000, limcol=100000;
*);

$setenv GDXCOMPRESS 1

option LP = CPLEX;
option reslim = 259200;
miso.optfile = 1;

$onecho > cplex.opt
$ife %DEBUG%=0 names no
lpmethod 4
predual -1
lpmethod 4
solutiontype 2
threads %THREADS%
barepcomp %ACCURACY%
$offecho

if (opti_sense < 0,
solve miso minimizing accounting_objective using lp;
else
solve miso maximizing accounting_objective using lp;
);