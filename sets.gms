
$onEmpty

* ==== base dimensions ====
set dummy_year_ordering          / 1970*2100 /;

* nodesData is aggregated to nodesModel via BATINCLUDE
set nodesModel / 
$include %DATADIR%/set_nodesModel.dat
/;
set nodesModelToCalc(nodesModel) / 
$include %DATADIR%/set_nodesModelSel.dat
/;
*$IFE %DEBUG%<>1 set nodesModelToCalc(nodesModel) / #nodesModel /;
*$IFE %DEBUG%=1  set nodesModelToCalc(nodesModel);
*$IFE %DEBUG%=1  nodesModelToCalc(nodesModel)$(ORD(nodesModel) < 9) = yes;
set nodesModelSel(nodesModel)

alias (nodesModel,nodesModel_a)

* timeData is aggregated to timeModel via BATINCLUDE
set timeModel                                    / t0001*t8760 /;
$IFE %DEBUG%<>1 set timeModelToCalc(timeModel)   / t0001*t8760 /;
$IFE %DEBUG%=1  set timeModelToCalc(timeModel)   / t0001*t0008 /;
set timeModelSel(timeModel)

* Year dimension for technology vintage classes
set vintage                      / 1970, 1980, 1990, 2000, 2010, 2012, 2020, 2030, 2040, 2050 /;
alias (vintage,vintage_a);

* Year dimension for the optimization
set years                        / 1970, 1980, 1990, 2000, 2010, 2012, 2020, 2030, 2040, 2050, 2060, 2070 /;
set yearsToCalc(years)           /                                     2020, 2030, 2040, 2050             /;
set yearsSel(years)


* ==== commodities ====
set commodity /
$include %DATADIR%/set_commodities.dat
/;


* ==== indicators ====
set indicator /
$include %DATADIR%/set_indicators.dat
/;

alias (indicator,indicator_a)


* ==== distance types ====
set distanceType / land, sea /;


* ==== technologies ====

$onMulti
set techs /
$include %DATADIR%/set_converter_techs.dat
/;
set techs /
$include %DATADIR%/set_storage_techs.dat
/;
set techs /
$include %DATADIR%/set_transport_techs.dat
/;
set techs /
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
set sourcesink_techs /
$include %DATADIR%/set_sourcesink_techs.dat
/;


* ==== activities ====
set activity / 
$include %DATADIR%/set_activities.dat
/;

$offEmpty
