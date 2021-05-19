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
$offVerbatim

* inherit in optimframeToCalc the optiframe elements within map_optiframe
option optiframeToCalc < map_optiframe;

* for resilience
set timestepEvent(timeModel) /
$include %DATADIR%/set_timestepEvent.dat
/;

scalar timeofEvent;
timeofEvent = 0;

loop (timeModel,
     timeofEvent = timeofEvent + 1;
     break$timestepEvent(timeModel);

);
display timeofEvent;

if (timeofEvent >= card(timeModelToCalc),
    abort "The time of extreme event is out of the temporal scope" ;
);

set optiframeSlice /timebeforeEvent, timeafterEvent/;
set maptimeSlice(optiframeSlice,timeModelToCalc);
maptimeSlice(optiframeSlice,timeModelToCalc)$ (ord(optiframeSlice)=1 and ord(timeModelToCalc)< timeofEvent) = yes;
maptimeSlice(optiframeSlice,timeModelToCalc)$ (ord(optiframeSlice)=2 and ord(timeModelToCalc)>= timeofEvent) = yes;
set timestepToFix(timeModel);
timestepToFix(timeModel) = no;
timesteptoFix(timeModelToCalc)$(ord(timeModelToCalc)+1 = timeofEvent) = yes;

scalar timestepsTotal;
timestepsTotal = card(timeModelToCalc);
scalar timestepsPostEvent;


* ==== define set of converters without slack ====
set converter_techs_real(converter_techs);
converter_techs_real(converter_techs) = yes;

loop ( optiframeToCalc,
    yearsSel(years) = no;
    yearsSel(years)$map_optiframe(optiframeToCalc,years) = yes;
    yearsToFix(years)$(years.val < smin(years_a$yearsSel(years_a), years_a.val)) = yes;
    accYearsToFix(accYears)$(sum(years$(sameas(years,accYears) and years.val < smin(years_a$yearsSel(years_a), years_a.val)), 1) > 0) = yes;
    timeModelSel(timeModel)$timeModelToCalc(timeModel) = yes;
    nodesModelSel(nodesModel)$nodesModelToCalc(nodesModel) = yes;

    display accYearsToFix;

* ===== Step 1: normal run for whole year ======
converter_outageProfile(nodesModel,years,converter_techs,timeModel) = 0.0;
transport_outageProfile(linksModel,years,transport_techs,timeModel) = 0.0;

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

* Optimize and log values
         if (opti_sense < 0,
         solve miso minimizing accounting_objective using mip;
         else
         solve miso maximizing accounting_objective using mip;
         );

         put_utility 'log' / 'Model status ' miso.modelstat:0:0;
         put_utility 'log' / 'Objectiv value ' accounting_objective.l:0:3;

* ===== Step 2: for resilience analysis post extreme event =====

* setting functionality parameters 
converter_outageProfile(nodesModel,years,converter_techs,timeModel)
   $(converter_outageProfile_dummy(nodesModel,years,converter_techs,timeModel) > 0
     AND converter_outageProfile_dummy(nodesModel,years,converter_techs,timeModel) <= 1)
         = converter_outageProfile_dummy(nodesModel,years,converter_techs,timeModel);
         
transport_outageProfile(linksModel,years,transport_techs,timeModel)
    $(transport_outageProfile_dummy(linksModel,years,transport_techs,timeModel) <= 1
    AND transport_outageProfile_dummy(linksModel,years,transport_techs,timeModel) > 0)
        = transport_outageProfile_dummy(linksModel,years,transport_techs,timeModel);

* Fix decision for year selected and optimized
    converter_unitsBuild.fx(nodesModelToCalc,yearsSel,converter_techs_real,vintage)
        = converter_unitsBuild.l(nodesModelToCalc,yearsSel,converter_techs_real,vintage);
    converter_unitsDecom.fx(nodesModelToCalc,yearsSel,converter_techs,vintage)
        = converter_unitsDecom.l(nodesModelToCalc,yearsSel,converter_techs,vintage);
    storage_unitsBuild.fx(nodesModelToCalc,yearsSel,storage_techs,vintage)
        = storage_unitsBuild.l(nodesModelToCalc,yearsSel,storage_techs,vintage);
    storage_unitsDecom.fx(nodesModelToCalc,yearsSel,storage_techs,vintage)
        = storage_unitsDecom.l(nodesModelToCalc,yearsSel,storage_techs,vintage);
    transport_linesBuild.fx(linksModelToCalc,yearsSel,transport_techs,vintage)
        = transport_linesBuild.l(linksModelToCalc,yearsSel,transport_techs,vintage);
    transport_linesDecom.fx(linksModelToCalc,yearsSel,transport_techs,vintage)
        = transport_linesDecom.l(linksModelToCalc,yearsSel,transport_techs,vintage);

* fixing storage level for last timestep equal to that of time step just before event
    storage_level.fx(timeModelToCalc,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
         $(ord(timeModelToCalc) = card(timeModelToCalc))
           = sum(timestepToFix,
                 storage_level.l(timestepToFix,nodesModelSel,yearsSel,storage_techs,vintage,commodity));

* changing timeModelSel to time since event until end of year
    timeModelSel(timeModel)= no;
    timeModelSel(timeModelToCalc)$(maptimeSlice("timeafterEvent",timeModelToCalc))=yes;
    timestepsPostEvent = card(timeModelSel);


* ===== Optimize for resilience and log values =====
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
