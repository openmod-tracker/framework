
$onEmpty
$offListing


* ==== model time steps ====
* timeData is aggregated to timeModel via BATINCLUDE
set timeModel                                    / t0001*t8760 /;
$IFE %DEBUG%<>1 set timeModelToCalc(timeModel)   / t0001*t8760 /;
$IFE %DEBUG%=1  set timeModelToCalc(timeModel)   / t0001*t0008 /;
set timeModelSel(timeModel)


* ==== model regions ====

set nodesModel(*) / 
$ondelim
$if exist %gams.scrDir%/set_nodesModel.csv $include %gams.scrDir%/set_nodesModel.csv
$offdelim
$if not exist %gams.scrDir%/set_nodesModel.csv $log "No set elements for nodesModel included - you need to specify regions in order to run the model!"
/;
alias (nodesModel,nodesModel_a)

set nodesData(*) / 
$ondelim
$if exist %gams.scrDir%/set_nodesData.csv $include %gams.scrDir%/set_nodesData.csv
$offdelim
$if not exist %gams.scrDir%/set_nodesData.csv $log "No set elements for nodesData included - you need to specify regions in order to run the model!"
/;

set nodesModelToCalc(nodesModel) / 
$ondelim
$if exist %gams.scrDir%/set_nodesModelSel.csv $include %gams.scrDir%/set_nodesModelSel.csv
$offdelim
$if not exist %gams.scrDir%/set_nodesModelSel.csv $log "No set elements for nodesModelSel included, using all elements in nodesModel."
$offdelim
$if not exist %gams.scrDir%/set_nodesModelSel.csv #nodesModel
/;
alias (nodesModelToCalc,nodesModelToCalc_a)

set nodesModelSel(nodesModel)
alias (nodesModelSel,nodesModelSel_a)


set aggregateNodesModel(nodesData,nodesModel) / 
$ondelim
$if exist %gams.scrDir%/map_aggregateNodesModel.csv $include %gams.scrDir%/map_aggregateNodesModel.csv
$offdelim
$if not exist %gams.scrDir%/map_aggregateNodesModel.csv $log "No set elements for nodesData to nodesModel mapping included, automatic mapping based on same names."
/;
$offdelim
$if not exist %gams.scrDir%/map_aggregateNodesModel.csv aggregateNodesModel(nodesData,nodesModel)$(sameas(nodesData,nodesModel)) = yes;


* ==== model years ====
* enforce chronological ordering of years by adding dummy years to UEL
set dummy_year_ordering          / 1900*2200 /;

* Year dimension for technology vintage classes
set vintage(*) / 
$ondelim
$if exist %gams.scrDir%/set_years.csv $include %gams.scrDir%/set_years.csv
$offdelim
$if not exist %gams.scrDir%/set_years.csv $log "No set elements for vintage included - you need to specify years in order to run the model!"
/;
alias (vintage,vintage_a);

* Year dimension for the optimization
set years(*) /
$ondelim
$if exist %gams.scrDir%/set_years.csv $include %gams.scrDir%/set_years.csv
$offdelim
$if not exist %gams.scrDir%/set_years.csv $log "No set elements for years included - you need to specify years in order to run the model!"
/;
set yearsToCalc(years) /
$ondelim
$if exist %gams.scrDir%/set_yearsSel.csv $include %gams.scrDir%/set_yearsSel.csv
$offdelim
$if not exist %gams.scrDir%/set_yearsSel.csv $log "No set elements for yearsSel included - you need to specify years in order to run the model!"
/;
set yearsSel(years)
set yearsToFix(years);
alias (years,years_a);


* ==== activities ====
set activity(*) /
$ondelim
$if exist %gams.scrDir%/set_activities.csv $include %gams.scrDir%/set_activities.csv
$offdelim
$if not exist %gams.scrDir%/set_activities.csv $log "No set elements for activities included."
/;

* ==== grid segments ====
set gridSegments(*) /
$ondelim
$if exist %gams.scrDir%/set_gridSegments.csv $include %gams.scrDir%/set_gridSegments.csv
$offdelim
$if not exist %gams.scrDir%/set_gridSegments.csv $log "No set elements for grid segments included."
/;


* ==== transport links ====
set linksData(*) /
$ondelim
$if exist %gams.scrDir%/set_linksData.csv $include %gams.scrDir%/set_linksData.csv
$offdelim
$if not exist %gams.scrDir%/set_linksData.csv $log "No set elements for linksData included."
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
$ondelim
$if exist %gams.scrDir%/set_commodities.csv $include %gams.scrDir%/set_commodities.csv
$offdelim
$if not exist %gams.scrDir%/set_commodities.csv $log "No set elements for commodities included."
/;

* ==== indicators ====
set indicator(*) /
$ondelim
$if exist %gams.scrDir%/set_indicators.csv $include %gams.scrDir%/set_indicators.csv
$offdelim
$if not exist %gams.scrDir%/set_indicators.csv $log "No set elements for indicators included."
/;
alias (indicator,indicator_a)


* ==== technologies ====
$onMulti
set techs(*) /
$ondelim
$if exist %gams.scrDir%/set_converter_techs.csv $include %gams.scrDir%/set_converter_techs.csv
/;
set techs(*) /
$ondelim
$if exist %gams.scrDir%/set_storage_techs.csv $include %gams.scrDir%/set_storage_techs.csv
/;
set techs(*) /
$ondelim
$if exist %gams.scrDir%/set_transport_techs.csv $include %gams.scrDir%/set_transport_techs.csv
/;
set techs(*) /
$ondelim
$if exist %gams.scrDir%/set_sourcesink_techs.csv $include %gams.scrDir%/set_sourcesink_techs.csv
/;
$offMulti

set converter_techs(techs) /
$ondelim
$if exist %gams.scrDir%/set_converter_techs.csv $include %gams.scrDir%/set_converter_techs.csv
$offdelim
$if not exist %gams.scrDir%/set_converter_techs.csv $log "No set elements for converter technologies included."
/;
set storage_techs(techs) /
$ondelim
$if exist %gams.scrDir%/set_storage_techs.csv $include %gams.scrDir%/set_storage_techs.csv
$offdelim
$if not exist %gams.scrDir%/set_storage_techs.csv $log "No set elements for storage technologies included."
/;
set transport_techs(techs) /
$ondelim
$if exist %gams.scrDir%/set_transport_techs.csv $include %gams.scrDir%/set_transport_techs.csv
$offdelim
$if not exist %gams.scrDir%/set_transport_techs.csv $log "No set elements for transport technologies included."
/;
set sourcesink_techs(techs) /
$ondelim
$if exist %gams.scrDir%/set_sourcesink_techs.csv $include %gams.scrDir%/set_sourcesink_techs.csv
$offdelim
$if not exist %gams.scrDir%/set_sourcesink_techs.csv $log "No set elements for source and sink technologies included."
/;


* ==== sets and mappings for aggregations ====

set accNodes(*) /
$ondelim
$if exist %gams.scrDir%/set_accNodes.csv $include %gams.scrDir%/set_accNodes.csv
$offdelim
$if not exist %gams.scrDir%/set_accNodes.csv $log "No set elements for accounting nodes included."
/;

set accNodesStd / global /;
set accYearsStd / horizon /;

set accNodesData
/
  #accNodes
  #accNodesStd
  #nodesData
/;

set accNodesModel
/
  #accNodes
  #accNodesStd
  #nodesModelToCalc
/;
alias(accNodesModel,accNodesModel_a);

set accYears 
/
  #accYearsStd
  #years
/;
alias(accYears,accYears_a);

set map_accModelRegions(nodesModel,accNodesModel);
set map_accAccRegions(accNodesModel,accNodesModel);
set map_accModelYears(years,accYears);
set map_accAccYears(accYears,accYears);


set map_accNodesLoad(nodesData,accNodes) / 
$ondelim
$if exist %gams.scrDir%/map_accNodes.csv $include %gams.scrDir%/map_accNodes.csv
$offdelim
$if not exist %gams.scrDir%/map_accNodes.csv $log "No set elements for nodesData to nodesAcc mapping included."
/;
$offdelim
$onListing
$offEmpty

map_accModelRegions(nodesModelToCalc,accNodesModel)
    $sum((nodesData,accNodes)$(sameas(accNodesModel,accNodes)
                                and map_accNodesLoad(nodesData,accNodes)
                                and aggregateNodesModel(nodesData,nodesModelToCalc)), 1) 
    = yes;


map_accModelRegions(nodesModelToCalc,accNodesModel)$(sameas(nodesModelToCalc,accNodesModel)) = yes;
map_accModelRegions(nodesModelToCalc,"global") = yes;
map_accAccRegions(accNodesModel,accNodesModel_a)$(sameas(accNodesModel,accNodesModel_a)) = yes;
map_accAccRegions(accNodesModel,"global")$(sum(nodesModelToCalc$sameas(accNodesModel,nodesModelToCalc), 1)) = yes;

map_accModelYears(yearsToCalc,accYears)$(sameas(yearsToCalc,accYears)) = yes;
map_accModelYears(yearsToCalc,"horizon") = yes;
map_accAccYears(accYears,accYears_a)$(sameas(accYears,accYears_a)) = yes;
map_accAccYears(accYears,"horizon")$(sum(yearsToCalc$sameas(accYears,yearsToCalc), 1)) = yes;


set accNodesModelSel(accNodesModel);
set accYearsSel(accYears);
set accYearsToFix(accYears);
option accNodesModelSel < map_accModelRegions;
option accYearsSel < map_accModelYears;

Execute_Unload "debug_acc.gdx" map_accAccRegions, map_accAccYears