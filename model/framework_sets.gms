
$onEmpty
$offListing


* ==== model time steps ====
* timeData is aggregated to timeModel via BATINCLUDE
set timeModel                                    / t0001*t8760 /;
$IFE %DEBUG%<>1 set timeModelToCalc(timeModel)   / t0001*t8760 /;
$IFE %DEBUG%=1  set timeModelToCalc(timeModel)   / t0001*t0008 /;
set timeModelSel(timeModel)


* ==== model regions ====

set nodesData(*) / 
$if exist %DATADIR%/set_nodesData.dat $include %DATADIR%/set_nodesData.dat
$if not exist %DATADIR%/set_nodesData.dat $log "No set elements for nodesData included - you need to specify regions in order to run the model!"
/;

set nodesModel(*) / 
$if exist %DATADIR%/set_nodesModel.dat $include %DATADIR%/set_nodesModel.dat
$if not exist %DATADIR%/set_nodesModel.dat $log "No set elements for nodesModel included, using all elements in nodesData."
$if not exist %DATADIR%/set_nodesModel.dat #nodesData
/;
alias (nodesModel,nodesModel_a)

set nodesModelToCalc(nodesModel) / 
$if exist %DATADIR%/set_nodesModelSel.dat $include %DATADIR%/set_nodesModelSel.dat
$if not exist %DATADIR%/set_nodesModelSel.dat $log "No set elements for nodesModelSel included, using all elements in nodesModel."
$if not exist %DATADIR%/set_nodesModelSel.dat #nodesModel
/;
alias (nodesModelToCalc,nodesModelToCalc_a)

set nodesModelSel(nodesModel)
alias (nodesModelSel,nodesModelSel_a)


set aggregateNodesModel(nodesData,nodesModel) / 
$if exist %DATADIR%/map_aggregateNodesModel.dat $include %DATADIR%/map_aggregateNodesModel.dat
$if not exist %DATADIR%/map_aggregateNodesModel.dat $log "No set elements for nodesData to nodesModel mapping included, automatic mapping based on same names."
/;
$if not exist %DATADIR%/map_aggregateNodesModel.dat aggregateNodesModel(nodesData,nodesModel)$(sameas(nodesData,nodesModel)) = yes;


* ==== model years ====
* enforce chronological ordering of years by adding dummy years to UEL
set dummy_year_ordering          / 1900*2200 /;

* Year dimension for technology vintage classes
set vintage(*) / 
$if exist %DATADIR%/set_years.dat $include %DATADIR%/set_years.dat
$if not exist %DATADIR%/set_years.dat $log "No set elements for vintage included - you need to specify years in order to run the model!"
/;
alias (vintage,vintage_a);

* Year dimension for the optimization
set years(*) /
$if exist %DATADIR%/set_years.dat $include %DATADIR%/set_years.dat
$if not exist %DATADIR%/set_years.dat $log "No set elements for years included - you need to specify years in order to run the model!"
/;
set yearsToCalc(years) /
$if exist %DATADIR%/set_yearsSel.dat $include %DATADIR%/set_yearsSel.dat
$if not exist %DATADIR%/set_yearsSel.dat $log "No set elements for yearsSel included - you need to specify years in order to run the model!"
/;
set yearsSel(years)
set yearsToFix(years);
alias (years,years_a);


* ==== activities ====
set activity(*) /
$if exist %DATADIR%/set_activities.dat $include %DATADIR%/set_activities.dat
$if not exist %DATADIR%/set_activities.dat $log "No set elements for activities included."
/;

* ==== grid segments ====
set gridSegments(*) /
$if exist %DATADIR%/set_gridSegments.dat $include %DATADIR%/set_gridSegments.dat
$if not exist %DATADIR%/set_gridSegments.dat $log "No set elements for grid segments included."
/;


* ==== transport links ====
set linksData(*) /
$if exist %DATADIR%/set_linksData.dat $include %DATADIR%/set_linksData.dat
$if not exist %DATADIR%/set_linksData.dat $log "No set elements for linksData included."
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
$if exist %DATADIR%/set_commodities.dat $include %DATADIR%/set_commodities.dat
$if not exist %DATADIR%/set_commodities.dat $log "No set elements for commodities included."
/;

* ==== indicators ====
set indicator(*) /
$if exist %DATADIR%/set_indicators.dat $include %DATADIR%/set_indicators.dat
$if not exist %DATADIR%/set_indicators.dat $log "No set elements for indicators included."
/;
alias (indicator,indicator_a)


* ==== technologies ====
$onMulti
set techs(*) /
$if exist %DATADIR%/set_converter_techs.dat $include %DATADIR%/set_converter_techs.dat
/;
set techs(*) /
$if exist %DATADIR%/set_storage_techs.dat $include %DATADIR%/set_storage_techs.dat
/;
set techs(*) /
$if exist %DATADIR%/set_transport_techs.dat $include %DATADIR%/set_transport_techs.dat
/;
set techs(*) /
$if exist %DATADIR%/set_sourcesink_techs.dat $include %DATADIR%/set_sourcesink_techs.dat
/;
$offMulti

set converter_techs(techs) /
$if exist %DATADIR%/set_converter_techs.dat $include %DATADIR%/set_converter_techs.dat
$if not exist %DATADIR%/set_converter_techs.dat $log "No set elements for converter technologies included."
/;
set storage_techs(techs) /
$if exist %DATADIR%/set_storage_techs.dat $include %DATADIR%/set_storage_techs.dat
$if not exist %DATADIR%/set_storage_techs.dat $log "No set elements for storage technologies included."
/;
set transport_techs(techs) /
$if exist %DATADIR%/set_transport_techs.dat $include %DATADIR%/set_transport_techs.dat
$if not exist %DATADIR%/set_transport_techs.dat $log "No set elements for transport technologies included."
/;
set sourcesink_techs(techs) /
$if exist %DATADIR%/set_sourcesink_techs.dat $include %DATADIR%/set_sourcesink_techs.dat
$if not exist %DATADIR%/set_sourcesink_techs.dat $log "No set elements for source and sink technologies included."
/;

$onListing
$offEmpty
