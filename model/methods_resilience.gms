$onVerbatim
$iftheni.method %method%==resilience

$ifi not "%gams.optdir%"=="" $if not dexist %gams.optdir% $ifi "%system.fileSys%"=="msnt" execute "mkdir %gams.optdir%"
$ifi not "%gams.optdir%"=="" $if not dexist %gams.optdir% $ifi "%system.fileSys%"=="unix" execute "mkdir -p %gams.optdir%"

* ==== global options ====
$if not set solver     $set solver            cplex
$if not set optfile    $set optfile           1
$if not set crossover  $set crossover         0
$if not set threads    $set threads           4
$if not set accuracy   $set accuracy          1e-6
$if not set names      $set names             0
$if not set rerun      $set rerun             0
$if not set pathopt    $set pathopt           foresight
$if not set epgap      $set epgap             1e-3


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
option optcr = %epgap%;
miso.optfile = %optfile%;


* ==== configure optionfiles ====

$iftheni.solver %solver%==cplex
file opt / "%gams.optdir%cplex.opt" /;
put opt;
$ife %debug%=0 $ife %names%=0 put "names no" /;
$ife %debug%=0 put "lpmethod 4" /;
put "predual -1" /;
$ife %rerun%=0 put "rerun no" /;
put "startalg 4" /;
put "epgap %epgap%" /;
$ife %crossover%=0 put "solutiontype 2" /;
put "threads %THREADS%" /;
put "barepcomp %ACCURACY%" /;
$if set cpumask put "cpumask %cpumask%" /;
putclose;

$elseifi.solver %solver%==gurobi
file opt / "%gams.optdir%gurobi.opt" /;
put opt;
$ife %debug%=0 $ife %names%=0 put "names no" /;
$ife %rerun%=1 put "rerun 1" /;
put "method 2" /;
put "mipgap %epgap%" /;
$ife %crossover%=0 put "crossover 0" /;
put "threads %THREADS%" /;
put "barconvtol %ACCURACY%" /;
putclose;

$elseifi.solver %solver%==xpress
file opt / "%gams.optdir%xpress.opt" /;
put opt;
$ife %rerun%=1 put "rerun 1" /;
put "algorithm barrier" /;
$ife %crossover%=0 put "crossover 0" /;
put "threads %THREADS%" /;
put "optimalityTol %ACCURACY%" /;
putclose;

$elseifi.solver %solver%==convert
file opt / "%gams.optdir%convert.opt" /;
put opt;
put "CplexLP %gams.optdir%miso.lp" /;
put "CplexMPS %gams.optdir%miso.mps" /;
put "Dict %gams.optdir%dict.txt" /;
putclose;

$else.solver
$abort "No valid solver specified. Used solvers are CPLEX, Gurobi, XPRESS, or Convert"

$endif.solver


* ==== solve the problem ====

* mapping from optimization frame to years
$eval numYearsToCalc card(yearsToCalc)

* for resilience
$eval numOutageEvents card(outage_events)
$eval numOutageEventsPlusOne card(outage_events)+1

parameter outage_lin_time(outage_events);
outage_lin_time(outage_events) = 0;
loop (outage_events,
    outage_lin_time(outage_events) =
        smin((yearsToCalc,timeModel)
            $((sum((nodesModel,converter_techs), converter_outageProfileAll(outage_events,nodesModel,yearsToCalc,converter_techs,timeModel))
             + sum((linksModel,transport_techs), transport_outageProfileAll(outage_events,linksModel,yearsToCalc,transport_techs,timeModel)))
             > 0), ord(timeModel) + card(timeModel) * (yearsToCalc.val - smin(years, years.val)));
);
display outage_lin_time;

$iftheni.pathopt %pathopt%==foresight
set optiframe / of1 * of%numOutageEventsPlusOne% /;
set optiframeToCalc(optiframe);
display optiframe;

alias(outage_events, outage_events_a);
set map_optiframe_event(optiframe,outage_events);
map_optiframe_event(optiframe,outage_events) = (ord(optiframe) = sum(outage_events_a$(outage_lin_time(outage_events_a) <= outage_lin_time(outage_events)), 1) + 1);
display map_optiframe_event;

set map_optiframe(optiframe,years);
map_optiframe(optiframe,years) = sum((outage_events,nodesModel,timeModel,converter_techs)$map_optiframe_event(optiframe, outage_events), converter_outageProfileAll(outage_events,nodesModel,years,converter_techs,timeModel))
                                 + sum((outage_events,linksModel,timeModel,transport_techs)$map_optiframe_event(optiframe, outage_events), transport_outageProfileAll(outage_events,linksModel,years,transport_techs,timeModel));
map_optiframe('of1',yearsToCalc) = Yes
display map_optiframe;

set map_optiframe_time(optiframe,timeModel);
alias(timeModel, tm);
map_optiframe_time(optiframe,timeModel) = sum((outage_events,years,nodesModel,converter_techs)$map_optiframe_event(optiframe, outage_events), converter_outageProfileAll(outage_events,nodesModel,years,converter_techs,timeModel))
                                          + sum((outage_events,years,linksModel,transport_techs)$map_optiframe_event(optiframe, outage_events), transport_outageProfileAll(outage_events,linksModel,years,transport_techs,timeModel));
map_optiframe_time(optiframe,timeModel) = sum(tm$(ord(tm) <= ord(timeModel)), map_optiframe_time(optiframe,tm)) and timeModelToCalc(timeModel);
map_optiframe_time('of1',timeModelToCalc) = Yes
display map_optiframe_time;

$else.pathopt
$abort "When using the resilience method, the only currently supported path optimization mode is 'foresight'."
$endif.pathopt
$offVerbatim

* inherit in optimframeToCalc the optiframe elements within map_optiframe
option optiframeToCalc < map_optiframe;

* ==== define set of converters without slack ====
set converter_techs_real(converter_techs);
converter_techs_real(converter_techs) = yes;

set timeModelToFix(timeModel);
set yearsOutage(years);

scalar eventCurrentlyActive;
converter_activity.l(timeModel,nodesModel,years,converter_techs,vintage,activity)$converter_usedTech(nodesModel,years,converter_techs,vintage) = 0.0;
storage_level.l(timeModel,nodesModel,years,storage_techs,vintage,commodity)$storage_usedTech(nodesModel,years,storage_techs,vintage) = 0.0;
transport_flowAlong.l(timeModel,linksModel,years,transport_techs,vintage)$transport_usedTech(linksModel,years,transport_techs,vintage) = 0.0;
transport_flowAgainst.l(timeModel,linksModel,years,transport_techs,vintage)$transport_usedTech(linksModel,years,transport_techs,vintage) = 0.0;

* === Debugging hack
* set optiframeSelection(optiframe) / of1, of2, of3 /;
* optiframeToCalc(optiframe) = no;
* optiframeToCalc(optiframe)$optiframeSelection(optiframe) = yes;

loop ( optiframeToCalc,
    eventCurrentlyActive = sum(outage_events, map_optiframe_event(optiframeToCalc, outage_events));
    yearsOutage(years) = no;
    yearsOutage(years)$(map_optiframe(optiframeToCalc,years) and eventCurrentlyActive) = yes;
    yearsSel(years) = no;
    yearsSel(years)$(years.val >= smin(years_a$map_optiframe(optiframeToCalc, years_a), years_a.val)) = yes;
	yearsToFix(years) = no;
    yearsToFix(years)$(years.val < smin(years_a$yearsSel(years_a), years_a.val)) = yes;
	accYearsToFix(accYears) = no;
    accYearsToFix(accYears)$(sum(years$(sameas(years,accYears) and years.val < smin(years_a$yearsSel(years_a), years_a.val)), 1) > 0) = yes;
	timeModelSel(timeModel) = no;
    timeModelSel(timeModel)$timeModelToCalc(timeModel) = yes;
	timeModelToFix(timeModel) = no;
	timeModelToFix(timeModel)$timeModelToCalc(timeModel) = not map_optiframe_time(optiframeToCalc, timeModel);
    nodesModelSel(nodesModel)$nodesModelToCalc(nodesModel) = yes;
    
    display yearsSel;
    display yearsOutage;
    display yearsToFix;
    display timeModelToFix;	

    converter_outageProfileSel(nodesModel,years,converter_techs,timeModel)$(sum(vintage$converter_usedTech(nodesModel,years,converter_techs,vintage), 1) > 0) = 0.0;
    transport_outageProfileSel(linksModel,years,transport_techs,timeModel)$(sum(vintage$transport_usedTech(linksModel,years,transport_techs,vintage), 1) > 0) = 0.0;

* setting outage parameters 
    converter_outageProfileSel(nodesModel,years,converter_techs,timeModel)
        = sum(outage_events$map_optiframe_event(optiframeToCalc, outage_events), converter_outageProfileAll(outage_events,nodesModel,years,converter_techs,timeModel));
             
    transport_outageProfileSel(linksModel,years,transport_techs,timeModel)
        = sum(outage_events$map_optiframe_event(optiframeToCalc, outage_events), transport_outageProfileAll(outage_events,linksModel,years,transport_techs,timeModel));
	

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
    accounting_indicator.fx(accNodesModel,accYearsToFix,indicator)
            = accounting_indicator.l(accNodesModel,accYearsToFix,indicator);
			
* Fix time dependent variables for years previously optimized
    converter_activity.fx(timeModelToCalc,nodesModelToCalc,yearsToFix,converter_techs,vintage,activity)
	    = converter_activity.l(timeModelToCalc,nodesModelToCalc,yearsToFix,converter_techs,vintage,activity);
    storage_level.fx(timeModelToCalc,nodesModelToCalc,yearsToFix,storage_techs,vintage,commodity)
		= storage_level.l(timeModelToCalc,nodesModelToCalc,yearsToFix,storage_techs,vintage,commodity);
    transport_flowAlong.fx(timeModelToCalc,linksModelToCalc,yearsToFix,transport_techs,vintage)
		= transport_flowAlong.l(timeModelToCalc,linksModelToCalc,yearsToFix,transport_techs,vintage);
    transport_flowAgainst.fx(timeModelToCalc,linksModelToCalc,yearsToFix,transport_techs,vintage)
		= transport_flowAgainst.l(timeModelToCalc,linksModelToCalc,yearsToFix,transport_techs,vintage);

* Fix decision for selected years if an unforseen outage event takes place since the optimizer should not build extra capacities to compensate for it
    converter_unitsBuild.fx(nodesModelToCalc,yearsSel,converter_techs_real,vintage)$eventCurrentlyActive
        = converter_unitsBuild.l(nodesModelToCalc,yearsSel,converter_techs_real,vintage);
    converter_unitsDecom.fx(nodesModelToCalc,yearsSel,converter_techs,vintage)$eventCurrentlyActive
        = converter_unitsDecom.l(nodesModelToCalc,yearsSel,converter_techs,vintage);
    storage_unitsBuild.fx(nodesModelToCalc,yearsSel,storage_techs,vintage)$eventCurrentlyActive
        = storage_unitsBuild.l(nodesModelToCalc,yearsSel,storage_techs,vintage);
    storage_unitsDecom.fx(nodesModelToCalc,yearsSel,storage_techs,vintage)$eventCurrentlyActive
        = storage_unitsDecom.l(nodesModelToCalc,yearsSel,storage_techs,vintage);
    transport_linesBuild.fx(linksModelToCalc,yearsSel,transport_techs,vintage)$eventCurrentlyActive
        = transport_linesBuild.l(linksModelToCalc,yearsSel,transport_techs,vintage);
    transport_linesDecom.fx(linksModelToCalc,yearsSel,transport_techs,vintage)$eventCurrentlyActive
        = transport_linesDecom.l(linksModelToCalc,yearsSel,transport_techs,vintage);
		
* Fix time dependent variables for timesteps if an unforseen outage event takes place since the optimizer should not have the chance to prepare
    converter_activity.fx(timeModelToFix,nodesModelToCalc,yearsOutage,converter_techs,vintage,activity)$eventCurrentlyActive
	    = converter_activity.l(timeModelToFix,nodesModelToCalc,yearsOutage,converter_techs,vintage,activity);
    storage_level.fx(timeModelToFix,nodesModelToCalc,yearsOutage,storage_techs,vintage,commodity)$eventCurrentlyActive
		= storage_level.l(timeModelToFix,nodesModelToCalc,yearsOutage,storage_techs,vintage,commodity);

* Optimize and log values
    if (opti_sense < 0,
        solve miso minimizing accounting_objective using mip;
    else
        solve miso maximizing accounting_objective using mip;
    );

        put_utility 'log' / 'Model status ' miso.modelstat:0:0;
        put_utility 'log' / 'Objectiv value ' accounting_objective.l:0:3;
);

$onVerbatim
$endif.method
$offVerbatim
