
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
<<<<<<< HEAD
            $( converter_coefficient(converter_techs,vintage,activity,commodity,"coefficient") <> 0
                AND converter_usedTech(nodesModel,years,converter_techs,vintage) ), 1);
=======
            $( converter_activityParam(converter_techs,vintage,activity,commodity,"coefficient") <> 0
                and converter_usedTech(nodesModel,years,converter_techs,vintage) ), 1);
>>>>>>> master

balance_usedStorage(nodesModel,years,commodity)
    = sum ((storage_techs,vintage,activity)
            $(storage_sizeParam(storage_techs,vintage,commodity,"size") <> 0
                and storage_usedTech(nodesModel,years,storage_techs,vintage) ), 1);

balance_usedTransport(nodesModel,years,commodity)
    = sum ((linksModel,transport_techs,vintage)
<<<<<<< HEAD
            $(transport_coefficient(transport_techs,vintage,commodity,"coefficient") <> 0
                AND transport_incidenceModel(nodesModel,linksModel) <> 0), 1);
=======
            $(transport_sizeParam(transport_techs,vintage,commodity,"size") <> 0
                and transport_incidenceModel(nodesModel,linksModel) <> 0), 1);
>>>>>>> master

option balance_usedSourceSink < sourcesink_enabled;

balance_usedBalance(nodesModel,years,commodity)
    $(balance_usedConverter(nodesModel,years,commodity)
        or balance_usedStorage(nodesModel,years,commodity)
        or balance_usedTransport(nodesModel,years,commodity)
        or balance_usedSourceSink(nodesModel,years,commodity) )
    = yes;


* ==== definition of equations ====

Eq_balance_commodites(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,commodity)
    $balance_usedBalance(nodesModelSel,yearsSel,commodity)
    ..
*converter
    sum((converter_techs,vintage,activity)
            $( converter_coefficient(converter_techs,vintage,activity,commodity,"coefficient") <> 0
                AND converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage) ),
        converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
        * converter_coefficientProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity,commodity) )

* storages
    + sum((storage_techs,vintage)
            $( storage_sizeParam(storage_techs,vintage,commodity,"size") <> 0
                and storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage) ),
        storage_level(timeModelToCalc--1,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
            * (1 + storage_sizeParam(storage_techs,vintage,commodity,"selfdischarge")) 
        - storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity))

* transport
    + sum((linksModel,transport_techs,vintage)
            $(transport_usedTech(linksModel,yearsSel,transport_techs,vintage)
                and linksModelToCalc(linksModel)),
        (   transport_flowAlong(timeModelSel,linksModel,yearsSel,transport_techs,vintage)
                $(transport_incidenceModel(nodesModelSel,linksModel) > 0)
          + transport_flowAgainst(timeModelSel,linksModel,yearsSel,transport_techs,vintage) 
                $(transport_incidenceModel(nodesModelSel,linksModel) < 0) )
        * transport_coefficient(transport_techs,vintage,commodity,"coefficient"))

    - sum((linksModel,transport_techs,vintage)
            $(transport_usedTech(linksModel,yearsSel,transport_techs,vintage)
                and linksModelToCalc(linksModel)),
        (   transport_flowAlong(timeModelSel,linksModel,yearsSel,transport_techs,vintage)
                $(transport_incidenceModel(nodesModelSel,linksModel) < 0)
          + transport_flowAgainst(timeModelSel,linksModel,yearsSel,transport_techs,vintage) 
                $(transport_incidenceModel(nodesModelSel,linksModel) > 0) )
        * transport_coefficient(transport_techs,vintage,commodity,"coefficient"))
        
    + 0.5 * sum((linksModel,transport_techs,vintage)
            $(transport_usedTech(linksModel,yearsSel,transport_techs,vintage)
                AND linksModelToCalc(linksModel)),
        (   transport_flowAlong(timeModelSel,linksModel,yearsSel,transport_techs,vintage)
                $(transport_incidenceModel(nodesModelSel,linksModel) <> 0)
          + transport_flowAgainst(timeModelSel,linksModel,yearsSel,transport_techs,vintage) 
                $(transport_incidenceModel(nodesModelSel,linksModel) <> 0) )
        * ( transport_coefPerFlow(transport_techs,vintage,commodity,"coefPerFlow")
            + sum(distanceType,
                transport_coefPerDistance(transport_techs,vintage,commodity,distanceType,"coefPerDistance")
                * transport_distanceParam(linksModel,distanceType,"distance"))))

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
