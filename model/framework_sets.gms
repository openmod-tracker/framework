
$onEmpty
$offListing


* ==== model time steps ====
* timeData is aggregated to timeModel via BATINCLUDE
set timeModel                                    / t0001*t8760 /;
$IFE %DEBUG%<>1 set timeModelToCalc(timeModel)   / t0001*t8760 /;
$IFE %DEBUG%=1  set timeModelToCalc(timeModel)   / t0001*t0008 /;
set timeModelSel(timeModel)


* ==== model regions ====

set nodesModel / 
$include %DATADIR%/set_nodesModel.dat
/;
alias (nodesModel,nodesModel_a)

set nodesModelToCalc(nodesModel) / 
$include %DATADIR%/set_nodesModelSel.dat
/;
alias (nodesModelToCalc,nodesModelToCalc_a)

set nodesModelSel(nodesModel)
alias (nodesModelSel,nodesModelSel_a)

set nodesData / 
$include %DATADIR%/set_nodesData.dat
/;

set aggregateNodesModel(nodesData,nodesModel) / 
$include %DATADIR%/map_aggregateNodesModel.dat
/;


* ==== model years ====
set dummy_year_ordering          / 1960*2150 /;

* Year dimension for technology vintage classes
set vintage / 
$include %DATADIR%/set_years.dat
/;
alias (vintage,vintage_a);

* Year dimension for the optimization
set years /
$include %DATADIR%/set_years.dat
/;
set yearsToCalc(years) /
$include %DATADIR%/set_yearsSel.dat
/;
set yearsSel(years)
set yearsToFix(years);
alias (years,years_a);

* ==== activities ====
set activity(*) /
$include %DATADIR%/set_activities.dat
/;


* ==== grid segments ====
set gridSegments(*) /
$include %DATADIR%/set_gridSegments.dat
/;


* ==== transport links ====
set linksData(*) /
$include %DATADIR%/set_linksData.dat
/;
alias (linksData, linksData_a)

$eval maxlinks card(linksData)
set linksModel / link1*link%maxlinks% /;

$eval maxcycle card(linksModel)
set cycles / c1*c%maxcycle% /;


* ==== distance types ====
set distanceType / land, sea /;


* ==== commodities ====
set commodity(*) /
$include %DATADIR%/set_commodities.dat
/;


* ==== indicators ====
set indicator(*) /
$include %DATADIR%/set_indicators.dat
/;
alias (indicator,indicator_a)


* ==== technologies ====
$onMulti
set techs(*) /
$include %DATADIR%/set_converter_techs.dat
/;
set techs(*) /
$include %DATADIR%/set_storage_techs.dat
/;
set techs(*) /
$include %DATADIR%/set_transport_techs.dat
/;
set techs(*) /
$include %DATADIR%/set_sourcesink_techs.dat
/;
$offMulti


set converter_techs(techs) /
$include %DATADIR%/set_converter_techs.dat
/;
set storage_techs(techs) /
$include %DATADIR%/set_storage_techs.dat
/;
set transport_techs(techs) /
$include %DATADIR%/set_transport_techs.dat
/;
set sourcesink_techs(techs) /
$include %DATADIR%/set_sourcesink_techs.dat
/;


$onListing
$offEmpty
