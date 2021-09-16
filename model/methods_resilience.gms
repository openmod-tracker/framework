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
display outage_events;

$iftheni.pathopt %pathopt%==foresight
set optiframe / of1 * of%numOutageEventsPlusOne% /;
set optiframeToCalc(optiframe);
display optiframe;

set map_optiframe_event(optiframe,outage_events);
map_optiframe_event(optiframe,outage_events) = (ord(optiframe) = ord(outage_events) + 1);
display map_optiframe_event;

set map_optiframe(optiframe,years) / of1 . #yearsToCalc /;
map_optiframe(optiframe,years) = smax((outage_events,nodesModel,timeModel,converter_techs), converter_outageProfile_dummy(outage_events,nodesModel,years,converter_techs,timeModel) and map_optiframe_event(optiframe, outage_events));
map_optiframe('of1',yearsToCalc) = Yes
display map_optiframe;

set map_optiframe_time(optiframe,timeModel) / of1 . #timeModelToCalc /;
alias(timeModel, tm);
map_optiframe_time(optiframe,timeModel) = smax((outage_events,years,nodesModel,converter_techs)$map_optiframe_event(optiframe, outage_events), converter_outageProfile_dummy(outage_events,nodesModel,years,converter_techs,timeModel));
map_optiframe_time(optiframe,timeModel) = sum(tm$(ord(tm) <= ord(timeModel)), map_optiframe_time(optiframe,tm)) and timeModelToCalc(timeModel);
map_optiframe_time('of1',timeModelToCalc) = Yes
display map_optiframe_time;


$elseifi.pathopt %pathopt%==myopic
set map_optiframe(optiframe,years) / #optiframe : #yearsToCalc /;
$elseifi.pathopt %pathopt%==target
set map_optiframe(optiframe,years);
map_optiframe(optiframe, years)$(ord(optiframe) = 1 and years.val = smax(years_a$yearsToCalc(years_a), years_a.val)) = yes;
$else.pathopt
$abort "No valid pathopt mode specified. Use either foresight, myopic or target"
$endif.pathopt
$offVerbatim



* inherit in optimframeToCalc the optiframe elements within map_optiframe
option optiframeToCalc < map_optiframe;

* ==== define set of converters without slack ====
set converter_techs_real(converter_techs);
converter_techs_real(converter_techs) = yes;

set timeModelToFix(timeModel);

scalar eventCurrentlyActive;
converter_activity.l(timeModel,nodesModel,years,converter_techs,vintage,activity) = 0.0;
storage_level.l(timeModel,nodesModel,years,storage_techs,vintage,commodity) = 0.0;

* === Debugging hack
* set optiframeSelection(optiframe) / of3 /;
* optiframeToCalc(optiframe) = no;
* optiframeToCalc(optiframe)$optiframeSelection(optiframe) = yes;

loop ( optiframeToCalc,
    yearsSel(years) = no;
    yearsSel(years)$map_optiframe(optiframeToCalc,years) = yes;
	yearsToFix(years) = no;
    yearsToFix(years)$(years.val < smin(years_a$yearsSel(years_a), years_a.val)) = yes;
	yearsToFix(years)$(years.val > smax(years_a$yearsSel(years_a), years_a.val)) = yes;
	accYearsToFix(accYears) = no;
    accYearsToFix(accYears)$(sum(years$(sameas(years,accYears) and years.val < smin(years_a$yearsSel(years_a), years_a.val)), 1) > 0) = yes;
	accYearsToFix(accYears)$(sum(years$(sameas(years,accYears) and years.val > smax(years_a$yearsSel(years_a), years_a.val)), 1) > 0) = yes;
	timeModelSel(timeModel) = no;
    timeModelSel(timeModel)$timeModelToCalc(timeModel) = map_optiframe_time(optiframeToCalc, timeModel);
	timeModelToFix(timeModel) = no;
	timeModelToFix(timeModel)$timeModelToCalc(timeModel) = not map_optiframe_time(optiframeToCalc, timeModel);
    nodesModelSel(nodesModel)$nodesModelToCalc(nodesModel) = yes;
	
	eventCurrentlyActive = sum(outage_events, map_optiframe_event(optiframeToCalc, outage_events));
	
*	display timeModelSel;
	display timeModelToFix;
	display yearsSel;
	display yearsToFix;
	display accYears;
    display accYearsToFix;
	display eventCurrentlyActive;
	display nodesModelSel;

converter_outageProfile(nodesModel,years,converter_techs,timeModel) = 0.0;
transport_outageProfile(linksModel,years,transport_techs,timeModel) = 0.0;

* setting outage parameters 
converter_outageProfile(nodesModel,years,converter_techs,timeModel)
        = smax(outage_events$map_optiframe_event(optiframeToCalc, outage_events), converter_outageProfile_dummy(outage_events,nodesModel,years,converter_techs,timeModel));
converter_outageProfile(nodesModel,years,converter_techs,timeModel)
		$(converter_outageProfile(nodesModel,years,converter_techs,timeModel) < 0)
		= 0;
         
transport_outageProfile(linksModel,years,transport_techs,timeModel)
        = smax(outage_events$map_optiframe_event(optiframeToCalc, outage_events), transport_outageProfile_dummy(outage_events,linksModel,years,transport_techs,timeModel));
transport_outageProfile(linksModel,years,transport_techs,timeModel)
		$(transport_outageProfile(linksModel,years,transport_techs,timeModel) < 0)
		= 0;
		
    display converter_outageProfile;
    display transport_outageProfile;
	
* Reset fixed variables from previous optiframes
    converter_unitsBuild.up(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        = INF;
	converter_unitsBuild.lo(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        = 0;
    converter_unitsDecom.up(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        = INF;
	converter_unitsDecom.lo(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        = 0;
    storage_unitsBuild.up(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
        = INF;
	storage_unitsBuild.lo(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
        = 0;
    storage_unitsDecom.up(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
        = INF;
	storage_unitsDecom.lo(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
        = 0;
    transport_linesBuild.up(linksModelToCalc,yearsToCalc,transport_techs,vintage)
        = INF;
	transport_linesBuild.lo(linksModelToCalc,yearsToCalc,transport_techs,vintage)
        = 0;
    transport_linesDecom.up(linksModelToCalc,yearsToCalc,transport_techs,vintage)
        = INF;
	transport_linesDecom.lo(linksModelToCalc,yearsToCalc,transport_techs,vintage)
        = 0;
    accounting_indicator.up(accNodesModel,accYears,indicator)
        = INF;
	accounting_indicator.lo(accNodesModel,accYears,indicator)
        = 0;
    converter_activity.up(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity)
	    = INF;
	converter_activity.lo(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity)
	    = 0;
	storage_level.up(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
		= INF;
	storage_level.lo(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
		= 0;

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
			
* Fix time dependent variables for years previously optimized in case of myopic or foresight
    converter_activity.fx(timeModelToCalc,nodesModelToCalc,yearsToFix,converter_techs,vintage,activity)
	    = converter_activity.l(timeModelToCalc,nodesModelToCalc,yearsToFix,converter_techs,vintage,activity);
	storage_level.fx(timeModelToCalc,nodesModelToCalc,yearsToFix,storage_techs,vintage,commodity)
		= storage_level.l(timeModelToCalc,nodesModelToCalc,yearsToFix,storage_techs,vintage,commodity);

* Fix decision for selected year if an unforseen outage event takes place since the optimizer should not build extra capacities to compensate for it
    converter_unitsBuild.fx(nodesModelToCalc,yearsSel,converter_techs_real,vintage)$(eventCurrentlyActive > 0)
        = converter_unitsBuild.l(nodesModelToCalc,yearsSel,converter_techs_real,vintage);
    converter_unitsDecom.fx(nodesModelToCalc,yearsSel,converter_techs,vintage)$(eventCurrentlyActive > 0)
        = converter_unitsDecom.l(nodesModelToCalc,yearsSel,converter_techs,vintage);
    storage_unitsBuild.fx(nodesModelToCalc,yearsSel,storage_techs,vintage)$(eventCurrentlyActive > 0)
        = storage_unitsBuild.l(nodesModelToCalc,yearsSel,storage_techs,vintage);
    storage_unitsDecom.fx(nodesModelToCalc,yearsSel,storage_techs,vintage)$(eventCurrentlyActive > 0)
        = storage_unitsDecom.l(nodesModelToCalc,yearsSel,storage_techs,vintage);
    transport_linesBuild.fx(linksModelToCalc,yearsSel,transport_techs,vintage)$(eventCurrentlyActive > 0)
        = transport_linesBuild.l(linksModelToCalc,yearsSel,transport_techs,vintage);
    transport_linesDecom.fx(linksModelToCalc,yearsSel,transport_techs,vintage)$(eventCurrentlyActive > 0)
        = transport_linesDecom.l(linksModelToCalc,yearsSel,transport_techs,vintage);
		
* Fix time dependent variables for timesteps if an unforseen outage event takes place since the optimizer should not have the chance to prepare
    converter_activity.fx(timeModelToFix,nodesModelToCalc,yearsSel,converter_techs,vintage,activity)$(eventCurrentlyActive > 0)
	    = converter_activity.l(timeModelToFix,nodesModelToCalc,yearsSel,converter_techs,vintage,activity);
    storage_level.fx(timeModelToFix,nodesModelToCalc,yearsSel,storage_techs,vintage,commodity)$(eventCurrentlyActive > 0)
		= storage_level.l(timeModelToFix,nodesModelToCalc,yearsSel,storage_techs,vintage,commodity);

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
