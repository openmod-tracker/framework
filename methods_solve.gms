
* ==== setup optimization ====
yearsSel(years)$yearsToCalc(years) = yes;
timeModelSel(timeModel)$(ord(timeModel)<9000) = yes;
nodesModelSel("DE") = yes;

if (sum(nodesModelSel, 1)>10 or sum(timeModelSel, 1)>50,
   option limrow=0, limcol=0, solprint=silent;
else
   option limrow=100000, limcol=100000;
);

miso.optfile = 1;
$onecho > cplex.opt
lpmethod 4
solutiontype 2
threads %THREADS%
barepcomp %ACCURACY%
$offecho

if (opti_sense<0,
Solve Miso minimizing accounting_objective using LP;
else
Solve Miso maximizing accounting_objective using LP;
);