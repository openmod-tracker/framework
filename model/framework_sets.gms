
$if not set pathopt    $set pathopt           foresight

$onEmpty
$offListing
* ==== model time steps ====
* timeData is aggregated to timeModel via BATINCLUDE
set timeModel                                    / t0001*t8760 /;
$onVerbatim
$ife %DEBUG%=0  set timeModelToCalc(timeModel)   / t0001*t8760 /;
$ife %DEBUG%=1  set timeModelToCalc(timeModel)   / t0008*t0016 /;
$ife %DEBUG%=2  set timeModelToCalc(timeModel)   / t0001*t0048 /;

$if not set aggregatelinks   $setglobal aggregatelinks    1
$offVerbatim


set timeModelSel(timeModel)


* ==== model regions ====

set nodesModel(*) / 
$onDelim
$if exist %gams.scrDir%/set_nodesmodel.csv $include %gams.scrDir%/set_nodesmodel.csv
$offDelim
$if not exist %gams.scrDir%/set_nodesmodel.csv $log "No set elements for nodesModel included - you need to specify regions in order to run the model!"
/;
alias (nodesModel,nodesModel_a)

set nodesData(*) / 
$onDelim
$if exist %gams.scrDir%/set_nodesdata.csv $include %gams.scrDir%/set_nodesdata.csv
$offDelim
$if not exist %gams.scrDir%/set_nodesdata.csv $log "No set elements for nodesData included - you need to specify regions in order to run the model!"
/;

set nodesModelToCalc(nodesModel) / 
$onDelim
$if exist %gams.scrDir%/set_nodesmodelsel.csv $include %gams.scrDir%/set_nodesmodelsel.csv
$offDelim
$if not exist %gams.scrDir%/set_nodesmodelsel.csv $log "No set elements for nodesModelSel included, using all elements in nodesModel."
$offDelim
$if not exist %gams.scrDir%/set_nodesmodelsel.csv #nodesModel
/;
alias (nodesModelToCalc,nodesModelToCalc_a)

set nodesModelSel(nodesModel)
alias (nodesModelSel,nodesModelSel_a)


set aggregateNodesModel(nodesData,nodesModel) / 
$onDelim
$if exist %gams.scrDir%/map_aggregatenodesmodel.csv $include %gams.scrDir%/map_aggregatenodesmodel.csv
$offDelim
$if not exist %gams.scrDir%/map_aggregatenodesmodel.csv $log "No set elements for nodesData to nodesModel mapping included, automatic mapping based on same names."
/;
$offDelim
$if not exist %gams.scrDir%/map_aggregatenodesmodel.csv aggregateNodesModel(nodesData,nodesModel)$(sameas(nodesData,nodesModel)) = yes;


* ==== model years ====
* enforce chronological ordering of years by adding dummy years to UEL
set dummy_year_ordering          / 1900*2200 /;

* Year dimension for technology vintage classes
set vintage(*) / 
$onDelim
$if exist %gams.scrDir%/set_years.csv $include %gams.scrDir%/set_years.csv
$offDelim
$if not exist %gams.scrDir%/set_years.csv $log "No set elements for vintage included - you need to specify years in order to run the model!"
/;
alias (vintage,vintage_a);

* Year dimension for the optimization
set years(*) /
$onDelim
$if exist %gams.scrDir%/set_years.csv $include %gams.scrDir%/set_years.csv
$offDelim
$if not exist %gams.scrDir%/set_years.csv $log "No set elements for years included - you need to specify years in order to run the model!"
/;
set yearsToCalc(years) /
$onDelim
$if exist %gams.scrDir%/set_yearssel.csv $include %gams.scrDir%/set_yearssel.csv
$offDelim
$if not exist %gams.scrDir%/set_yearssel.csv $log "No set elements for yearsSel included - you need to specify years in order to run the model!"
/;
alias (years,years_a,years_aa);
alias (yearsToCalc,yearsToCalc_a);
set yearsToFix(years);
set yearsSel(years)


* mapping from optimization frame to years - should be moved to framework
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

parameter yearsLen(yearsToCalc);
yearsLen(yearsToCalc)
    = smin(yearsToCalc_a$(yearsToCalc_a.val > yearsToCalc.val), yearsToCalc_a.val - yearsToCalc.val);
display yearsLen;


* ==== activities ====
set activity(*) /
$onDelim
$if exist %gams.scrDir%/set_activities.csv $include %gams.scrDir%/set_activities.csv
$offDelim
$if not exist %gams.scrDir%/set_activities.csv $log "No set elements for activities included."
/;

* ==== grid segments ====
set gridSegments(*) /
$onDelim
$if exist %gams.scrDir%/set_gridsegments.csv $include %gams.scrDir%/set_gridsegments.csv
$offDelim
$if not exist %gams.scrDir%/set_gridsegments.csv $log "No set elements for grid segments included."
/;


* ==== transport links ====
set linksData(*) /
$onDelim
$if exist %gams.scrDir%/set_linksdata.csv $include %gams.scrDir%/set_linksdata.csv
$offDelim
$if not exist %gams.scrDir%/set_linksdata.csv $log "No set elements for linksData included."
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
$onDelim
$if exist %gams.scrDir%/set_commodities.csv $include %gams.scrDir%/set_commodities.csv
$offDelim
$if not exist %gams.scrDir%/set_commodities.csv $log "No set elements for commodities included."
/;
alias (commodity,commodity_a)

* ==== indicators ====
set indicator(*) /
$onDelim
$if exist %gams.scrDir%/set_indicators.csv $include %gams.scrDir%/set_indicators.csv
$offDelim
$if not exist %gams.scrDir%/set_indicators.csv $log "No set elements for indicators included."
/;
alias (indicator,indicator_a,indicator_aa)


* ==== technologies ====
$onMulti
set techs(*) /
$onDelim
$if exist %gams.scrDir%/set_converter_techs.csv $include %gams.scrDir%/set_converter_techs.csv
/;
set techs(*) /
$onDelim
$if exist %gams.scrDir%/set_storage_techs.csv $include %gams.scrDir%/set_storage_techs.csv
/;
set techs(*) /
$onDelim
$if exist %gams.scrDir%/set_transport_techs.csv $include %gams.scrDir%/set_transport_techs.csv
/;
set techs(*) /
$onDelim
$if exist %gams.scrDir%/set_sourcesink_techs.csv $include %gams.scrDir%/set_sourcesink_techs.csv
/;
$offMulti

set converter_techs(techs) /
$onDelim
$if exist %gams.scrDir%/set_converter_techs.csv $include %gams.scrDir%/set_converter_techs.csv
$offDelim
$if not exist %gams.scrDir%/set_converter_techs.csv $log "No set elements for converter technologies included."
/;
set storage_techs(techs) /
$onDelim
$if exist %gams.scrDir%/set_storage_techs.csv $include %gams.scrDir%/set_storage_techs.csv
$offDelim
$if not exist %gams.scrDir%/set_storage_techs.csv $log "No set elements for storage technologies included."
/;
set transport_techs(techs) /
$onDelim
$if exist %gams.scrDir%/set_transport_techs.csv $include %gams.scrDir%/set_transport_techs.csv
$offDelim
$if not exist %gams.scrDir%/set_transport_techs.csv $log "No set elements for transport technologies included."
/;
set sourcesink_techs(techs) /
$onDelim
$if exist %gams.scrDir%/set_sourcesink_techs.csv $include %gams.scrDir%/set_sourcesink_techs.csv
$offDelim
$if not exist %gams.scrDir%/set_sourcesink_techs.csv $log "No set elements for source and sink technologies included."
/;


* ==== sets and mappings for aggregations ====

set accNodes(*) /
$onDelim
$if exist %gams.scrDir%/set_accnodes.csv $include %gams.scrDir%/set_accnodes.csv
$offDelim
$if not exist %gams.scrDir%/set_accnodes.csv $log "No set elements for accounting nodes included."
/;

set accNodesStd / global /;
set accLinksStd / global /;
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
alias(accNodesModel,accNodesModel_a,accNodesModel_aa);

set accLinksData
/
  #accLinksStd
  #linksData
/;

set accLinksModel
/
  #accLinksStd
  #linksModel
/;

set accYears 
/
  #accYearsStd
  #yearsToCalc
/;
alias(accYears,accYears_a,accYears_aa);
set accYearsSel(accYears);

set accYearsToFix(accYears);
set map_accRegions(accNodesModel,accNodesModel);
set map_accYears(accYears,accYears);

set map_accNodesLoad(nodesData,accNodesModel) / 
$onDelim
$if exist %gams.scrDir%/map_accnodes.csv $include %gams.scrDir%/map_accnodes.csv
$offDelim
$if not exist %gams.scrDir%/map_accnodes.csv $log "No set elements for nodesData to nodesAcc mapping included."
/;
$offDelim
$onListing
$offEmpty

map_accRegions(accNodesModel_a,accNodesModel)
    $sum((nodesData, nodesModelToCalc)
            $( sameas(nodesModelToCalc,accNodesModel_a)
                and map_accNodesLoad(nodesData,accNodesModel)
                and aggregateNodesModel(nodesData,nodesModelToCalc)), 1)
    = yes;

map_accRegions(accNodesModel,"global")$sum(nodesModelToCalc$sameas(accNodesModel,nodesModelToCalc), 1) = yes;
map_accYears(accYears,"horizon")$sum(yearsToCalc$sameas(accYears,yearsToCalc), 1)  = yes;



* ==== links aggregation ====
$onEmpty
set pc_transport_linkStartEnd
    /
    start               "Region where the link connection starts"
    end                 "Region where the link connection ends"
    /;
table transport_linkStartEndLoad(linksData,nodesData,pc_transport_linkStartEnd)
$onDelim
$if exist %gams.scrDir%/transport_linkstartend.csv $include %gams.scrDir%/transport_linkstartend.csv
$offDelim
$if not exist %gams.scrDir%/transport_linkstartend.csv $log "No start-end mapping for transport lines included - this deactivates all transport lines!"
;
parameter transport_linkStartEndIn(nodesData,linksData,pc_transport_linkStartEnd);
option transport_linkStartEndIn < transport_linkStartEndLoad;
$offEmpty

set check_linkStartEnd(linksData);
check_linkStartEnd(linksData)
    $( sum(nodesData$transport_linkStartEndIn(nodesData,linksData,"start"), 1) <> 1
        or sum(nodesData$transport_linkStartEndIn(nodesData,linksData,"end"), 1) <> 1 )
    = yes;

abort$(sum(check_linkStartEnd(linksData), 1) > 0) "Core_Transport: One or more links do not have exactly one starting and one ending node"

parameter transport_linkStartEnd(nodesModel,linksData,pc_transport_linkStartEnd);
$batinclude %aggregateNodes% transport_linkStartEnd(nodesModel,linksData,pc_transport_linkStartEnd) transport_linkStartEndIn(nodesData,linksData,pc_transport_linkStartEnd) sum


* generate incidence matrix for linksData based on nodesData order
parameter transport_incidenceData(nodesModel,linksData);
transport_incidenceData(nodesModel,linksData)
    $( nodesModelToCalc(nodesModel)
        and (transport_linkStartEnd(nodesModel,linksData,"start")
                xor transport_linkStartEnd(nodesModel,linksData,"end")) )
    = yes;

* ignore explicit ordering 
$offOrder
transport_incidenceData(nodesModel,linksData)
    $(smin(nodesModel_a$(transport_incidenceData(nodesModel_a,linksData) <> 0), ord(nodesModel_a)) = ord(nodesModel)) = -1;


$onVerbatim
$ifthene.aggregateLinks %aggregatelinks%=1
$offVerbatim

set map_linksDataToNodes(linksData,nodesModel,nodesModel);
map_linksDataToNodes(linksData,nodesModel,nodesModel_a)
    $( nodesModelToCalc(nodesModel)
        and nodesModelToCalc(nodesModel_a)
        and transport_incidenceData(nodesModel,linksData) = 1
        and transport_incidenceData(nodesModel_a,linksData) = -1 )
    = yes;


* first calculate the min ordinate for each node node combination then assign the corresponding link model
parameter linkOrdNodesNodes(nodesModel,nodesModel);
linkOrdNodesNodes(nodesModel,nodesModel_a)
    $sum(linksData$map_linksDataToNodes(linksData,nodesModel,nodesModel_a), 1)
    = smin(linksData$map_linksDataToNodes(linksData,nodesModel,nodesModel_a), ord(linksData));

set map_linksModelToNodes(linksModel,nodesModel,nodesModel);
map_linksModelToNodes(linksModel,nodesModel,nodesModel_a)
    $(linkOrdNodesNodes(nodesModel,nodesModel_a)
        and (ord(linksModel) = linkOrdNodesNodes(nodesModel,nodesModel_a)))
    = yes;

    
set links_aggregateTemp(linksModel,linksData,nodesModel,nodesModel);
links_aggregateTemp(linksModel,linksData,nodesModel,nodesModel_a)
    $(map_linksDataToNodes(linksData,nodesModel,nodesModel_a)
        and map_linksModelToNodes(linksModel,nodesModel,nodesModel_a))
    = yes;

set links_aggregate(linksModel,linksData);
option links_aggregate < links_aggregateTemp;

$onVerbatim
$else.aggregateLinks
$offVerbatim
set links_aggregate(linksModel,linksData);
links_aggregate(linksModel,linksData)
    $(ord(linksModel) = ord(linksData))
    = yes;

$onVerbatim
$endif.aggregateLinks
$offVerbatim
$onOrder

set aggregateLinksModel(linksData,linksModel);
option aggregateLinksModel < links_aggregate;

parameter transport_incidenceModel(nodesModel,linksModel);
transport_incidenceModel(nodesModelToCalc,linksModel)
    = sum(linksData$links_aggregate(linksModel,linksData),
            transport_incidenceData(nodesModelToCalc,linksData));

transport_incidenceModel(nodesModelToCalc,linksModel)
    $(transport_incidenceModel(nodesModelToCalc,linksModel) < 0)
    = -1;

transport_incidenceModel(nodesModelToCalc,linksModel)
    $(transport_incidenceModel(nodesModelToCalc,linksModel) > 0)
    = 1;

set linksModelToCalc(linksModel);
option linksModelToCalc < transport_incidenceModel


* ==== Sets for outage events ====
$iftheni.resilience %method%==resilience

set outage_events /
$include %gams.scrDir%/set_resilience_outages.csv
/;

$endif.resilience



