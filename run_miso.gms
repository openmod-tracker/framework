$if  not set THREADS              $set THREADS           4
$if  not set ACCURACY             $set ACCURACY          1e-5

$include sets.gms
$include core_converter.gms
$include core_accounting.gms

Variable dummyObj;
Equation Eq_dummyObj;

Eq_dummyObj
    ..
    dummyObj
    =e=
    sum((nodesModelSel,converter_techs,yearsSel,vintage)
            $converter_usedTech(nodesModelSel,converter_techs,yearsSel,vintage),
        converter_unitsTotal(nodesModelSel,converter_techs,yearsSel,vintage)
        );

Model miso /
  M_core_converter
  Eq_dummyObj
  /;

yearsSel(years)$yearsToCalc(years) = yes;
timeModelSel(timeModel) = yes;
nodesModelSel("DE") = yes;

if (sum(nodesModelSel, 1)>10 or sum(timeModelSel, 1)>50,
   option limrow=0, limcol=0, solprint=silent;
);

miso.optfile = 1;
$onecho > cplex.opt
lpmethod 4
solutiontype 2
threads %THREADS%
barepcomp %ACCURACY%
$offecho



Solve Miso minimizing dummyObj using LP;