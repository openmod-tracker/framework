
$onVerbatim
$iftheni.method %method%==mga

$ifi not "%gams.optdir%"=="" $if not dexist %gams.optdir% $ifi "%system.fileSys%"=="msnt" execute "mkdir %gams.optdir%"
$ifi not "%gams.optdir%"=="" $if not dexist %gams.optdir% $ifi "%system.fileSys%"=="unix" execute "mkdir -p %gams.optdir%"

* ==== global options ====
$if not set solver        $set solver            cplex
$if not set optfile       $set optfile           1
$if not set crossover     $set crossover         0
$if not set threads       $set threads           4
$if not set accuracy      $set accuracy          1e-6
$if not set names         $set names             0
$if not set rerun         $set rerun             0
$if not set pathopt       $set pathopt           foresight
$if not set alternatives  $set alternatives      3

* ==== setup optimization ====
if ((sum(nodesModelToCalc, 1)<40 and sum(timeModelToCalc, 1)<25),
   option limrow=100000, limcol=100000;
else
   option limrow=0, limcol=0, solprint=off;
);

$setenv GDXCOMPRESS 1

option LP = %solver%;
option MIP = %solver%;
option MIQCP = %solver%;
option reslim = 259200;
option optcr = 1e-2;
miso.optfile = %optfile%;


* ==== configure optionfiles ====

$iftheni.solver %solver%==cplex
file opt / "%gams.optdir%cplex.opt" /;
put opt;
$ife %debug%=0 $ife %names%=0 put "names no" /;
$ife %debug%=0 put "lpmethod 4" /;
put "predual -1" /;
put "scaind -1" /;
$ife %rerun%=0 put "rerun no" /;
put "startalg 4" /;
put "epgap 1e-3" /;
put "optimalitytarget 3" /;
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
put "mipgap 1e-3" /;
$ife %crossover%=0 put "crossover 0" /;
put "threads %THREADS%" /;
put "barconvtol %ACCURACY%" /;
putclose;

$else.solver
$abort "No valid solver specified. Used solvers are CPLEX, Gurobi, XPRESS, or Convert"

$endif.solver


* ==== add equation for indicator distances metrics ====
set mga_alt / mga0 * mga%alternatives% /;
set mga_actAlt(mga_alt)

parameter mga_indicators(mga_alt,accNodesModel,accYears,indicator);
variable mga_objective;

equation Eq_mga_obj;
Eq_mga_obj
    ..
    mga_objective
    =e=
    sum(mga_actAlt,
        sum((accNodesModel,accYears,indicator)
                $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga") <> 0 ),
            power(accounting_indicator(accNodesModel,accYears,indicator)
                - mga_indicators(mga_actAlt,accNodesModel,accYears,indicator), 2)
        )
    );

equation Eq_mga_limitIndicator(accNodesModel,accYears,indicator);
Eq_mga_limitIndicator(accNodesModel,accYears,indicator)
    $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj") <> 0 )
    ..
    accounting_indicator(accNodesModel,accYears,indicator)
    =l=
    accounting_objective.l * 1.2;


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

option optiframeToCalc < map_optiframe;

loop ( optiframeToCalc,
    yearsSel(years) = no;
    yearsSel(years)$map_optiframe(optiframeToCalc,years) = yes;
    yearsToFix(years)$(years.val < smin(years_a$yearsSel(years_a), years_a.val)) = yes;
    accYearsToFix(accYears)$(sum(years$(sameas(years,accYears) and years.val < smin(years_a$yearsSel(years_a), years_a.val)), 1) > 0) = yes;
    timeModelSel(timeModel)$timeModelToCalc(timeModel) = yes;
    nodesModelSel(nodesModel)$nodesModelToCalc(nodesModel) = yes;
    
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
*    miso.holdFixed = 1;

    if (opti_sense < 0,
    solve miso minimizing accounting_objective using mip;
    else
    solve miso maximizing accounting_objective using mip;
    );

    put_utility 'log' / 'Model status ' miso.modelstat:0:0;
    put_utility 'log' / 'Objectiv value ' accounting_objective.l:0:3;

);


* ==== store base solution ====

mga_indicators(mga_alt,accNodesModel,accYears,indicator)
    $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
        and ord(mga_alt) = 1)
    = accounting_indicator.l(accNodesModel,accYears,indicator);
    
mga_actAlt(mga_alt)
    $(ord(mga_alt) = 1) 
    = yes;

display mga_actAlt, mga_indicators;

* ==== modify the model and generate the alternatives ====

model miso_mga
    / 
    miso
    - Eq_accounting_objective 
    + Eq_mga_limitIndicator 
    + Eq_mga_obj 
    /;

miso_mga.optfile = %optfile%;
solve miso_mga maximizing mga_objective using miqcp;

mga_indicators(mga_alt,accNodesModel,accYears,indicator)
    $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
        and ord(mga_alt) = 2)
    = accounting_indicator.l(accNodesModel,accYears,indicator);

mga_actAlt(mga_alt)
    $(ord(mga_alt) = 2) 
    = yes;

display mga_actAlt, mga_indicators;


solve miso_mga maximizing mga_objective using miqcp;

mga_indicators(mga_alt,accNodesModel,accYears,indicator)
    $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga")
        and ord(mga_alt) = 3)
    = accounting_indicator.l(accNodesModel,accYears,indicator);

mga_actAlt(mga_alt)
    $(ord(mga_alt) = 3) 
    = yes;

display mga_actAlt, mga_indicators;

$onVerbatim
$endif.method
$offVerbatim
