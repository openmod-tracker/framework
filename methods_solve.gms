
* ==== global options ====
$if not set THREADS    $set THREADS           4
$if not set ACCURACY   $set ACCURACY          1e-8

* ==== setup optimization ====
yearsSel(years)$yearsToCalc(years) = yes;
timeModelSel(timeModel)$timeModelToCalc(timeModel) = yes;
nodesModelSel(nodesModel)$nodesModelToCalc(nodesModel) = yes;

if ((sum(nodesModelSel, 1)<11 and sum(timeModelSel, 1)<25) or %debug%,
   option limrow=100000, limcol=100000;
else
   option limrow=0, limcol=0, solprint=off;
);

$setenv GDXCOMPRESS 1

option LP = CPLEX;
option reslim = 259200;
miso.optfile = 1;

file opt / cplex.opt /;
put opt;
$ife %DEBUG%=0 put "names no" /;
put "predual -1" /;
put "lpmethod 4" /;
put "solutiontype 2" /;
put "threads %THREADS%" /;
put "barepcomp %ACCURACY%" /;
$if set cpumask put "cpumask %cpumask%" /;
putclose;

if (opti_sense < 0,
solve miso minimizing accounting_objective using lp;
else
solve miso maximizing accounting_objective using lp;
);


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


Parameter line_losses(nodesModel,nodesModel,transport_techs,vintage);
line_losses(nodesModel,nodesModel_a,transport_techs,vintage)
    $( sum((yearsToCalc,commodity)
                $(transport_usedTechCom(nodesModel,nodesModel_a,yearsToCalc,transport_techs,vintage,commodity)
                    OR ( transport_usedTechCom(nodesModel_a,nodesModel,yearsToCalc,transport_techs,vintage,commodity)
                        AND transport_techParam(transport_techs,vintage,"symmetricNetwork") = 1 ) ), 1) > 0
        AND nodesModelToCalc(nodesModel) AND nodesModelToCalc(nodesModel_a))
    = ( 1 - sum(distanceType,
                    transport_lossParam(transport_techs,vintage,distanceType,"losses")
                    * transport_distanceParam(nodesModel,nodesModel_a,distanceType,"distance")) )

execute_unload "results_miso.gdx" timeseries_act, line_losses;