* ==== global options ====

$if not set solver     $set solver            cplex
$if not set optfile    $set optfile           1
$if not set crossover  $set crossover         0
$if not set threads    $set threads           4
$if not set accuracy   $set accuracy          1e-8
$if not set pathopt    $set pathopt           foresight
$if not set postcalc   $set postcalc          1

* ==== setup optimization ====
if ((sum(nodesModelToCalc, 1)<40 and sum(timeModelToCalc, 1)<25),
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
$abort "No valid solver specified. Used solvers are CPLEX, Gurobi, XPRESS, or Convert"

$endif.solver


* ==== solve the problem ====

* mapping from optimization frame to years
$eval numYearsToCalc card(yearsToCalc)
set optiframe / of1 * of%numYearsToCalc% /;
set optiframeToCalc(optiframe);

$iftheni.pathopt %pathopt%==foresight
set map_optiframe(optiframe,years) / of1 . #yearsToCalc /;
$elseifi.pathopt %pathopt%==myopic
set map_optiframe(optiframe,years) / #optiframe : #yearsToCalc /;
$elseifi.pathopt %pathopt%==target
set map_optiframe(optiframe,years);
map_optiframe(optiframe, years)$(ord(optiframe) = 1 and years.val = smax(years_a$yearsToCalc(years_a), years_a.val)) = yes;
$else.pathopt
$abort "No valid pathopt mode specified. Use either foresight, myopic or target"
$endif.pathopt

*inherit in optimframeToCalc the optiframe elements within map_optiframe
option optiframeToCalc < map_optiframe;

*time frame for rolling horizon

set optiframeRolHzn(timeModel);
*parameter  storage_level_prev_step(timeModel,nodesModel,years,storage_techs,vintage,commodity);

set optiframeSlices /timebeforeEvent, timeafterEvent/;



loop ( optiframeToCalc,
    yearsSel(years) = no;
    yearsSel(years)$map_optiframe(optiframeToCalc,years) = yes;
    yearsToFix(years)$(years.val < smin(years_a$yearsSel(years_a), years_a.val)) = yes;
    accYearsToFix(accYears)$(sum(years$(sameas(years,accYears) and years.val < smin(years_a$yearsSel(years_a), years_a.val)), 1) > 0) = yes;
*timeModelSel(timeModel)$timeModelToCalc(timeModel) = yes;
    optiframeRolHzn(timeModel)$timeModelToCalc(timeModel) = yes;

    nodesModelSel(nodesModel)$nodesModelToCalc(nodesModel) = yes;

    display accYearsToFix;


* Fix decision for years previously optimized in case of myopic or foresight
    converter_unitsBuild.fx(nodesModelToCalc,yearsToFix,converter_techs,vintage)
        = converter_unitsBuild.l(nodesModelToCalc,yearsToFix,converter_techs,vintage);
    converter_unitsDecom.fx(nodesModelToCalc,yearsToFix,converter_techs,vintage)
        = converter_unitsDecom.l(nodesModelToCalc,yearsToFix,converter_techs,vintage);
    storage_unitsBuild.fx(nodesModelToCalc,yearsToFix,storage_techs,vintage)
        = storage_unitsBuild.l(nodesModelToCalc,yearsToFix,storage_techs,vintage);
    storage_unitsDecom.fx(nodesModelToCalc,yearsToFix,storage_techs,vintage)
        = storage_unitsDecom.l(nodesModelToCalc,yearsToFix,storage_techs,vintage);
    transport_linesBuild.fx(linksModelToCalc,yearsToFix,transport_techs,vintage)
        = transport_linesBuild.l(linksModelToCalc,yearsToFix,transport_techs,vintage);
    transport_linesDecom.fx(linksModelToCalc,yearsToFix,transport_techs,vintage)
        = transport_linesDecom.l(linksModelToCalc,yearsToFix,transport_techs,vintage);

    loop(optiframeRolHzn,
     timeModelSel(timeModel)=no;
     timeModelSel(optiframeRolHzn)=yes;
     display timeModelSel;
    timestepToFix(timeModel)=no;
     timestepToFix(timeModelToCalc)$(sameas(optiframeRolHzn,timeModelToCalc+1)) = yes;
     accounting_indicator.fx(accNodesModel,accYearsToFix,indicator)
            = accounting_indicator.l(accNodesModel,accYearsToFix,indicator);

*TODO: fix storages
*yearsToFix(years)$(years.val < smin(years_a$yearsSel(years_a), years_a.val)) = yes;
*        storage_unitsBuild.fx(nodesModelToCalc,yearsToFix,storage_techs,vintage)
*        = storage_unitsBuild.l(nodesModelToCalc,yearsToFix,storage_techs,vintage);

*storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
*        - storage_level(timeModelToCalc--1,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
*            * (1 + storage_sizeParam(storage_techs,vintage,commodity,"selfdischarge")) )


     storage_level.fx(timestepToFix,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
          =storage_level.l(timestepToFix,nodesModelSel,yearsSel,storage_techs,vintage,commodity);

*        storage_unitsTotal.fx(nodesModelSel,yearsSel,storage_techs,vintage)
*         $((storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit') >= 0)
*         AND (storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsLowerLimit') > 0))
*         = storage_unitsTotal.l(nodesModelSel,yearsSel,storage_techs,vintage))


*        if( optiframeRolHzn.first,
*        storage_level_prev_step(optiframeRolHzn,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
*                 $((storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
*         AND (storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit') >= 0)
*         AND (storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsLowerLimit') > 0))
*                         = (storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit')
*                         * storage_techParam(storage_techs,vintage,"levelUpperLimit")
*                         * storage_sizeParam(storage_techs,vintage,commodity,"size"));
*         else
*         storage_level_prev_step(optiframeRolHzn,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
*                 $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
*                 = sum(timestepToFix, storage_level.l(timestepToFix,nodesModelSel,yearsSel,storage_techs,vintage,commodity));
*         );




*        storage_level.l(timeModelToCalc-1$(sameas(timeModelSel,timeModelToCalc)),nodesModelSel,yearsSel,storage_techs,vintage,commodity)
*            =storage_level.l(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity);
*ToDO: CO2 limit over all timesteps




* miso.holdFixed = 1;

* Optimize and log values
         if (opti_sense < 0,
         solve miso minimizing accounting_objective using mip;
         else
         solve miso maximizing accounting_objective using mip;
         );

         put_utility 'log' / 'Model status ' miso.modelstat:0:0;
         put_utility 'log' / 'Objectiv value ' accounting_objective.l:0:3;
    );

);


$ife %postcalc% $include %modeldir%/methods_postcalc.gms
