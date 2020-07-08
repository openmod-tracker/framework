
* ==== declaration of equations ====

Equations
  Eq_balance_commodites(timeModel,nodesModel,years,commodity
    ) "Balance for each commodity used in each timestep, region, and year";


* ==== calculation of mappings ====

set balance_usedConverter(nodesModel,years,commodity);
set balance_usedStorage(nodesModel,years,commodity);
set balance_usedTransport(nodesModel,years,commodity);
set balance_usedSourceSink(nodesModel,years,commodity);
set balance_usedBalance(nodesModel,years,commodity);

balance_usedConverter(nodesModel,years,commodity)
    = sum ((converter_techs,vintage,activity)
            $( converter_activityParam(converter_techs,vintage,activity,commodity,"coefficient") <> 0
                AND converter_usedTech(nodesModel,years,converter_techs,vintage) ), 1);

balance_usedStorage(nodesModel,years,commodity)
    = sum ((storage_techs,vintage,activity)
            $(storage_sizeParam(storage_techs,vintage,commodity,"size") <> 0
                AND storage_usedTech(nodesModel,years,storage_techs,vintage) ), 1);

balance_usedTransport(nodesModel,years,commodity)
    = sum ((linksModel,transport_techs,vintage)
            $(transport_sizeParam(transport_techs,vintage,commodity,"size") <> 0
                AND (    transport_linkStartEnd(linksModel,nodesModel,"start")
                      OR transport_linkStartEnd(linksModel,nodesModel,"end") )
                ), 1);

option balance_usedSourceSink < sourcesink_enabled;

balance_usedBalance(nodesModel,years,commodity)
    $(balance_usedConverter(nodesModel,years,commodity)
        OR balance_usedStorage(nodesModel,years,commodity)
*        OR balance_usedTransport(nodesModel,years,commodity)
        OR balance_usedSourceSink(nodesModel,years,commodity) )
    = yes;


* ==== definition of equations ====

Eq_balance_commodites(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,commodity)
    $balance_usedBalance(nodesModelSel,yearsSel,commodity)
    ..
*converter
    sum((converter_techs,vintage,activity)
            $( converter_activityParam(converter_techs,vintage,activity,commodity,"coefficient") <> 0
                AND converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage) ),
        converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
        * converter_activityParam(converter_techs,vintage,activity,commodity,"coefficient") )

* storages
    + sum((storage_techs,vintage)
            $( storage_sizeParam(storage_techs,vintage,commodity,"size") <> 0
                AND storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage) ),
        storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
        - storage_level(timeModelToCalc--1,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
            * (1 + storage_sizeParam(storage_techs,vintage,commodity,"selfdischarge")) )

* transport
    + sum((linksModel,transport_techs,vintage)
            $(transport_usedTechCom(linksModel,yearsSel,transport_techs,vintage,commodity)
                AND linksModelToCalc(linksModel)),
        (   transport_flowAlong(timeModelSel,linksModel,yearsSel,transport_techs,vintage,commodity)
                $(transport_linkStartEnd(linksModel,nodesModelSel,"end"))
          + transport_flowAgainst(timeModelSel,linksModel,yearsSel,transport_techs,vintage,commodity) 
                $(transport_linkStartEnd(linksModel,nodesModelSel,"start")
                    AND NOT transport_techParam(transport_techs,vintage,"flowUnidirectional")))
        * ( 1 - transport_sizeParam(transport_techs,vintage,commodity,"losses")
              - sum(distanceType,
                    transport_lossParam(transport_techs,vintage,distanceType,"losses")
                    * transport_distanceParam(linksModel,distanceType,"distance"))) )

    - sum((linksModel,transport_techs,vintage)
            $(transport_usedTechCom(linksModel,yearsSel,transport_techs,vintage,commodity)
                AND linksModelToCalc(linksModel)),
        (   transport_flowAlong(timeModelSel,linksModel,yearsSel,transport_techs,vintage,commodity)
                $(transport_linkStartEnd(linksModel,nodesModelSel,"start"))
          + transport_flowAgainst(timeModelSel,linksModel,yearsSel,transport_techs,vintage,commodity) 
                $(transport_linkStartEnd(linksModel,nodesModelSel,"end")
                    AND NOT transport_techParam(transport_techs,vintage,"flowUnidirectional"))) )

* sourcesink
    + sum((sourcesink_techs)
            $sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity),
        sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity))
    =e=
    0;




* ==== model definition ====

Model M_core_balance
/
  Eq_balance_commodites
/;
