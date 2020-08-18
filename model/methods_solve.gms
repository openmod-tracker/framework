
* ==== global options ====

$if not set solver     $set solver            cplex
$if not set optfile    $set optfile           1
$if not set crossover  $set crossover         0
$if not set threads    $set threads           4
$if not set accuracy   $set accuracy          1e-8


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

$elseifi.solver %solver%==convertLP
file opt / convert.opt /;
put opt;
put "CplexLP miso.lp" /;
putclose;

$elseifi.solver %solver%==convertMPS
file opt / convert.opt /;
put opt;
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


* TODO: outsource results to a seperate file with an option to deactivate
* ==== debugging postCalc ====

Parameter timeseries_act(timeModel,nodesModel,years,techs,commodity);
timeseries_act(timeModelToCalc,nodesModelToCalc,yearsToCalc,techs,commodity)
    = 
    sum((vintage,activity,converter_techs(techs))
            $( converter_activityParam(converter_techs,vintage,activity,commodity,"coefficient") <> 0
                AND converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) ),
        converter_activity.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity)
        * converter_activityParam(converter_techs,vintage,activity,commodity,"coefficient") )
    + sum((sourcesink_techs(techs))
            $( sourcesink_enabled(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) ),
        sourcesink_flow.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) )
    ;

Set capType / "build", "decom", "total" /;

Parameter converter_ratedInput(converter_techs,vintage,commodity);
converter_ratedInput(converter_techs,vintage,commodity)
    $(converter_techParam(converter_techs,vintage,"lifeTime") > 0)
    = smin(activity$converter_usedAct(converter_techs,vintage,activity), 
            converter_activityParam(converter_techs,vintage,activity,commodity,"coefficient"));
converter_ratedInput(converter_techs,vintage,commodity)
    $(converter_ratedInput(converter_techs,vintage,commodity) > 0)
    = 0;

Parameter converter_ratedOutput(converter_techs,vintage,commodity);
converter_ratedOutput(converter_techs,vintage,commodity)
    $(converter_techParam(converter_techs,vintage,"lifeTime") > 0)
    = smax(activity$converter_usedAct(converter_techs,vintage,activity), 
            converter_activityParam(converter_techs,vintage,activity,commodity,"coefficient"));
converter_ratedOutput(converter_techs,vintage,commodity)
    $(converter_ratedOutput(converter_techs,vintage,commodity) < 0)
    = 0;

Parameter converter_caps(nodesModel,years,converter_techs,vintage,commodity,capType);
converter_caps(nodesModelToCalc,yearsToCalc,converter_techs,vintage,commodity,"build")
    $(converter_ratedOutput(converter_techs,vintage,commodity) > 0)
    = converter_unitsBuild.l(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    * converter_ratedOutput(converter_techs,vintage,commodity);

converter_caps(nodesModelToCalc,yearsToCalc,converter_techs,vintage,commodity,"decom")
    $(converter_ratedOutput(converter_techs,vintage,commodity) > 0)
    = converter_unitsDecom.l(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    * converter_ratedOutput(converter_techs,vintage,commodity);

converter_caps(nodesModelToCalc,yearsToCalc,converter_techs,vintage,commodity,"total")
    $(converter_ratedOutput(converter_techs,vintage,commodity) > 0)
    = converter_unitsTotal.l(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    * converter_ratedOutput(converter_techs,vintage,commodity);

execute_unload "results_miso.gdx" timeseries_act;