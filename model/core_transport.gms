* SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
* SPDX-License-Identifier: BSD-3-Clause
* // # core_transport
* // The equations in this file describe the commodity transport in the model. 

$onVerbatim
$if not set opfmethod        $setglobal opfmethod         angle 

$iftheni.opfmethod %opfmethod%==kirchhoff
$log Core_transport: Using Kirchhoff DC optimal power flow
$elseifi.opfmethod %opfmethod%==angle
$log Core_transport: Using voltage angle based DC optimal power flow
$elseifi.opfmethod %opfmethod%==disable
$log Core_transport: Using DC transport instead of DC optimal power flow
$else.opfmethod
$abort Core_transport: No valid DC optimal power flow method
$endif.opfmethod
$offVerbatim

* ==== declaration of variables ====

integer variables
  transport_linesTotal_MIP(linksModel,years,transport_techs,vintage
    ) "Total integer number of active transport lines in the system"

positive variables
  transport_linesBuild(linksModel,years,transport_techs,vintage
    ) "Number of transport lines built"
  transport_linesDecom(linksModel,years,transport_techs,vintage
    ) "Number of transport lines decommissioned"
  transport_linesTotal(linksModel,years,transport_techs,vintage
    ) "Total number of active transport lines in the system"

  transport_flowAlong(timeModel,linksModel,years,transport_techs,vintage
    ) "Flow along the line for each time step"
  transport_flowAgainst(timeModel,linksModel,years,transport_techs,vintage
    ) "Flow against the line for each time step (for bidirectional lines)"

variables
  transport_dcopf_voltageAngle(timeModel,nodesModel,years,gridSegments
    ) "Net import / export to the grid segment modelled as DC optimal power flow"
;


* ==== collect input data from future interface modules ====
$offListing
$onEmpty

* // ### transport_linesParam
* // Transport line parameters describe the unit building and decommissioning of transport lines.
* // {table_transport_linesParam} 
set pc_transport_linesParam
    /
    linesBuild          "Exogenously given lines to be built in a given year",
    linesLowerLimit     "Lower limit on total lines for all vintage classes",
    linesUpperLimit     "Upper limit on total number of lines of all vintage classes",
    linesDelta          "Maximum allowed delta of lines per year",
    noExpansion         "Prevent expansion beyond exogenous capacity expansion",
    circuits            "Number of electrical circuits used for DC-opf reactance calculation"
    /;
table transport_linesParamIn(linksData,years,transport_techs,pc_transport_linesParam)
$onDelim
$if exist %gams.scrDir%/transport_linesparam.csv $include %gams.scrDir%/transport_linesparam.csv
$offDelim
$if not exist %gams.scrDir%/transport_linesparam.csv $log "No bounds for transport lines included"
;

* // ### transport_techParam
* // Transport tech parameters describe the operational properties of the transport lines.
* // {table_transport_techParam} 
set pc_transport_techParam
    /
    lifeTime            "Technical life time of the unit for calculating decommissioning.",
    freeDecom           "Allow decommissioning of the unit before the end of the technical life time.",
    mipLines            "Model the lines of the technology as integer values.",
    flowUnidirectional  "Allow lines to be used in only one direction (start to end).",
    flowLowerLimit      "Lower limit for the flow factor per line.",
    flowUpperLimit      "Upper limit for the flow factor per line."
    /;
table transport_techParam(transport_techs,vintage,pc_transport_techParam)
$onDelim
$if exist %gams.scrDir%/transport_techparam.csv $include %gams.scrDir%/transport_techparam.csv
$offDelim
$if not exist %gams.scrDir%/transport_techparam.csv $log "No technology parameters for transport lines included"
;

* // ### transport_coefficient
* // Transport coefficients describe the flow properties of the tranport lines.
* // {table_transport_coefficient} 
set pc_transport_coefficient
    /
    coefficient         "Coefficient for maximum commodity flow per line."
    size                "Deprecated with 0.2.0: Rated capacity and commodity per line."
    fixedLoss           "Deprecated with 0.2.0: Fixed loss per line independent of line length."
    /;
table transport_coefficient(transport_techs,vintage,commodity,pc_transport_coefficient)
$ondelim
$if exist %gams.scrDir%/transport_coefficient.csv $include %gams.scrDir%/transport_coefficient.csv
$if not exist %gams.scrDir%/transport_coefficient.csv $if exist %gams.scrDir%/transport_sizeparam.csv $include %gams.scrDir%/transport_sizeparam.csv
$if not exist %gams.scrDir%/transport_coefficient.csv $if exist %gams.scrDir%/transport_sizeparam.csv $log "Project is still using the old file name transport_sizeParam.dat, please change it to transport_coefficient.dat in the future."
$offdelim
$if not exist %gams.scrDir%/transport_coefficient.csv $log "No coefficients for maximum commodity flow included"
;

* // ### transport_coefPerFlow
* // Transport coefficients per flow describe the effect of flow events on transport lines.
* // {table_transport_coefficient} 
set pc_transport_coefPerFlow
    /
    coefPerFlow         "Coefficients for losses and gains per flow."
    /;
table transport_coefPerFlow(transport_techs,vintage,commodity,pc_transport_coefPerFlow)
$ondelim
$if exist %gams.scrDir%/transport_coefperflow.csv $include %gams.scrDir%/transport_coefperflow.csv
$offdelim
$if not exist %gams.scrDir%/transport_coefperflow.csv $log "No coefficients for losses and gains per flow included"
;

* // ### transport_coefPerDistance
* // Transport coefficients per flow describe the effect of flow events on transport lines as function of the distance.
* // {table_transport_coefPerDistance} 
set pc_transport_coefPerDistance
    /
    coefPerDistance     "Coefficients for losses and gains per flow times distance."
    /;
table transport_coefPerDistance(transport_techs,vintage,commodity,distanceType,pc_transport_coefPerDistance)
$ondelim
$if exist %gams.scrDir%/transport_coefperdistance.csv $include %gams.scrDir%/transport_coefperdistance.csv
$offdelim
$if not exist %gams.scrDir%/transport_coefperdistance.csv $log "No coefficients for losses and gains per flow times distance included"
;

* // ### transport_reactPerDistance
* // Transport coefficients per flow describe the effect of flow events on transport lines as function of the distance.
* // {table_transport_reactPerDistance} 
set pc_transport_reactPerDistance
    /
    reactPerDistance    "Electrical reactance per distance."
    /;
table transport_reactPerDistance(transport_techs,vintage,distanceType,pc_transport_reactPerDistance)
$ondelim
$if exist %gams.scrDir%/transport_reactperdistance.csv $include %gams.scrDir%/transport_reactperdistance.csv
$offdelim
$if not exist %gams.scrDir%/transport_reactperdistance.csv $log "No electrical reactance per distance included"
;

* // ### transport_lossParam(Deprecated)
* // Transport loss parameters describe length specific losses per technology.
* // {table_transport_lossParam} 
set pc_transport_lossParam 
    /
    specLoss            "Deprecated with 0.2.0: Length-specific loss per technology and distance type."
    specReactance       "Deprecated with 0.2.0: Length-specific reactance per technology and distance type."
    /;
table transport_lossParam(transport_techs,vintage,distanceType,pc_transport_lossParam)
$onDelim
$if exist %gams.scrDir%/transport_lossparam.csv $include %gams.scrDir%/transport_lossparam.csv
$offDelim
$if not exist %gams.scrDir%/transport_lossparam.csv $log "No losses per distance for transport lines included"
;

* // ### transport_distanceParam
* // Describe distance information of the lines.
* // {table_transport_distanceParam} 
set pc_transport_distanceParam
    /
    distance            "Physical distance between two regions"
    /;
table transport_distanceParamIn(linksData,distanceType,pc_transport_distanceParam)
$onDelim
$if exist %gams.scrDir%/transport_distanceparam.csv $include %gams.scrDir%/transport_distanceparam.csv
$offDelim
$if not exist %gams.scrDir%/transport_distanceparam.csv $log "No distances for transport lines included"
;

* // ### transport_gridSegments
* // Describe grid segment information.
* // {table_transport_gridSegments} 
set pc_transport_gridSegments
    /
    useDCopf            "Use DC optimal power flow for the grid segment with all contained link and transport technology combinations"
    /;
table transport_gridSegmentsLoad(gridSegments,linksData,transport_techs,pc_transport_gridSegments)
$onDelim
$if exist %gams.scrDir%/transport_gridsegments.csv $include %gams.scrDir%/transport_gridsegments.csv
$offDelim
$if not exist %gams.scrDir%/transport_gridsegments.csv $log "No grid segements for transport lines included"
;
parameter transport_gridSegmentsIn(linksData,transport_techs,gridSegments,pc_transport_gridSegments);
option transport_gridSegmentsIn < transport_gridSegmentsLoad;

$offEmpty
$onListing


* ==== backward compatibility (deprecated with 0.2.0) ====
transport_coefficient(transport_techs,vintage,commodity,"coefficient")
    $(transport_coefficient(transport_techs,vintage,commodity,"coefficient") = 0
        and transport_coefficient(transport_techs,vintage,commodity,"size") <> 0)
    = transport_coefficient(transport_techs,vintage,commodity,"size");

transport_reactPerDistance(transport_techs,vintage,distanceType,"reactPerDistance")
    $(transport_reactPerDistance(transport_techs,vintage,distanceType,"reactPerDistance") = 0
        and transport_lossParam(transport_techs,vintage,distanceType,"specReactance") <> 0)
    = transport_lossParam(transport_techs,vintage,distanceType,"specReactance");

transport_coefPerDistance(transport_techs,vintage,commodity,distanceType,"coefPerDistance")
    $(transport_coefPerDistance(transport_techs,vintage,commodity,distanceType,"coefPerDistance") = 0
        and transport_lossParam(transport_techs,vintage,distanceType,"specLoss") <> 0)
    = transport_coefficient(transport_techs,vintage,commodity,"coefficient")
        * transport_lossParam(transport_techs,vintage,distanceType,"specLoss");

parameter transport_linesParam(linksModel,years,transport_techs,pc_transport_linesParam);
transport_linesParam(linksModelToCalc,years,transport_techs,pc_transport_linesParam)
    = sum(linksData$links_aggregate(linksModelToCalc,linksData), transport_linesParamIn(linksData,years,transport_techs,pc_transport_linesParam));


* === parameters for profile aggregation ===

set transport_finiteUnitLimit(linksModel,years,transport_techs);
transport_finiteUnitLimit(linksModelToCalc,yearsToCalc,transport_techs) 
    = sum(linksData$links_aggregate(linksModelToCalc,linksData), transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit")) > 0
        and sum(linksData$links_aggregate(linksModelToCalc,linksData), transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit")) < inf;

set transport_infiniteUnitLimit(linksModel,years,transport_techs);
transport_infiniteUnitLimit(linksModelToCalc,yearsToCalc,transport_techs) 
    = sum(linksData$links_aggregate(linksModelToCalc,linksData), transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit")) = inf;

* ==== outage profiles for resilience =====
$iftheni.resilience %method%==resilience
parameter transport_outageProfileSel(linksModel,years,transport_techs,timeModel);

$onEmpty
table transport_outageProfileIn(outage_events,linksData,years,transport_techs,timeModel)
$ondelim
$if exist %gams.scrDir%/transport_outageprofile.csv $include %gams.scrDir%/transport_outageprofile.csv
$if not exist %gams.scrDir%/transport_outageprofile.csv $if exist %gams.scrDir%/transport_linesfunctionalityparam.csv $include %gams.scrDir%/transport_linesfunctionalityparam.csv
$if not exist %gams.scrDir%/transport_outageprofile.csv $if exist %gams.scrDir%/transport_linesfunctionalityparam.csv $log "Project is still using the old file name transport_linesFunctionalityParam.dat, please change it to transport_outageProfile.dat in the future."
$offdelim
$if not exist %gams.scrDir%/transport_outageprofile.csv $if not exist %gams.scrDir%/transport_linesfunctionalityparam.csv $log "No coefficients for transport line outages included."
;

set transport_outage_hasProfileIn(outage_events,linksData,years,transport_techs);
option transport_outage_hasProfileIn < transport_outageProfileIn;

set transport_outage_hasProfile(outage_events,linksModel,years,transport_techs);
transport_outage_hasProfile(outage_events,linksModelToCalc,years,transport_techs)
    = sum(linksData$links_aggregate(linksModelToCalc,linksData),
            transport_outage_hasProfileIn(outage_events,linksData,years,transport_techs));

parameter transport_outageProfileAll(outage_events,linksModel,years,transport_techs,timeModel);
transport_outageProfileAll(outage_events,linksModelToCalc,yearsToCalc,transport_techs,timeModelToCalc)
    $(transport_outage_hasProfile(outage_events,linksModelToCalc,yearsToCalc,transport_techs)
        and transport_finiteUnitLimit(linksModelToCalc,yearsToCalc,transport_techs))
    = round(
    sum(linksData$links_aggregate(linksModelToCalc,linksData),
            transport_outageProfileIn(outage_events,linksData,yearsToCalc,transport_techs,timeModelToCalc)
            * transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit"))
    / sum(linksData$links_aggregate(linksModelToCalc,linksData),
            transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit"))
    , 6 );
	
transport_outageProfileAll(outage_events,linksModelToCalc,yearsToCalc,transport_techs,timeModelToCalc)
    $(transport_outage_hasProfile(outage_events,linksModelToCalc,yearsToCalc,transport_techs)
        and transport_infiniteUnitLimit(linksModelToCalc,yearsToCalc,transport_techs))
    = round(
    sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                    and transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit") = inf ),
            transport_outageProfileIn(outage_events,linksData,yearsToCalc,transport_techs,timeModelToCalc))
    / sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                    and transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit") = inf ),
            1)
    , 6);
$endif.resilience
$offEmpty

parameter transport_distanceParam(linksModel,distanceType,pc_transport_distanceParam);
transport_distanceParam(linksModelToCalc,distanceType,pc_transport_distanceParam)
    = sum(linksData$links_aggregate(linksModelToCalc,linksData), transport_distanceParamIn(linksData,distanceType,pc_transport_distanceParam))
        / sum(linksData$links_aggregate(linksModelToCalc,linksData), 1);

parameter transport_gridSegments(linksModel,transport_techs,gridSegments,pc_transport_gridSegments);
transport_gridSegments(linksModelToCalc,transport_techs,gridSegments,pc_transport_gridSegments)
    = smax(linksData$links_aggregate(linksModelToCalc,linksData), transport_gridSegmentsIn(linksData,transport_techs,gridSegments,pc_transport_gridSegments));

parameter transport_dcopf_Xtech(linksModel,years,transport_techs,vintage,gridSegments);
transport_dcopf_Xtech(linksModelToCalc,yearsToCalc,transport_techs,vintage,gridSegments)
    $(transport_gridSegments(linksModelToCalc,transport_techs,gridSegments,"useDCopf")
        and transport_linesParam(linksModelToCalc,yearsToCalc,transport_techs,"circuits") > 0 
        and sum(distanceType, transport_reactPerDistance(transport_techs,vintage,distanceType,"reactPerDistance")) > 0 )
    = round(1 / sum(linksData
                $links_aggregate(linksModelToCalc,linksData),
            1 / ( sum(distanceType,
                        transport_distanceParamIn(linksData,distanceType,"distance")
                        * transport_reactPerDistance(transport_techs,vintage,distanceType,"reactPerDistance"))
                    / transport_linesParam(linksModelToCalc,yearsToCalc,transport_techs,"circuits"))
        ), 6);


* ==== parameter modifications ====
transport_linesParam(linksModelToCalc,yearsToCalc,transport_techs,"linesLowerLimit")
    $sum(vintage, transport_techParam(transport_techs,vintage,"mipLines"))
    = floor(transport_linesParam(linksModelToCalc,yearsToCalc,transport_techs,"linesLowerLimit"));
transport_linesParam(linksModelToCalc,yearsToCalc,transport_techs,"linesUpperLimit")
    $sum(vintage, transport_techParam(transport_techs,vintage,"mipLines"))
    = ceil(transport_linesParam(linksModelToCalc,yearsToCalc,transport_techs,"linesUpperLimit"));


* ==== calculation of mappings ====

* Technologies with a lifeTime > 0 are available
set transport_availTech(linksModel,years,transport_techs,vintage);
transport_availTech(linksModel,years,transport_techs,vintage)
    $(vintage.val = smax(vintage_a$(vintage_a.val <= years.val
        and transport_techParam(transport_techs,vintage_a,"lifeTime") > 0), vintage_a.val))
    = yes;

* Technologies to optimize become unavailable if they have an unitsUpperLimit of 0
transport_availTech(linksModelToCalc,years,transport_techs,vintage)
    $(yearsToCalc(years) and transport_linesParam(linksModelToCalc,years,transport_techs,"linesUpperLimit") = 0 )
    = no;

* Technologies already built become unavailable if they have an unitsBuild of 0
transport_availTech(linksModelToCalc,years,transport_techs,vintage)
    $( ( not yearsToCalc(years)) and transport_linesParam(linksModelToCalc,years,transport_techs,"linesBuild") = 0 )
    = no;

* Used technologies are available technologies over their technical lifeTime
set transport_usedTech(linksModel,years,transport_techs,vintage);
transport_usedTech(linksModelToCalc,years,transport_techs,vintage)
    $(vintage.val <= years.val
        and years.val < smax(years_a$transport_availTech(linksModelToCalc,years_a,transport_techs,vintage),
                                years_a.val + transport_techParam(transport_techs,vintage,"lifeTime"))
        ) = yes;


* TODO: calculate nodes which were flipped for unidirectional lines - unidirectional lines also have to be aggregated seperately

* Mapping for grid segments using DC optimal power flow
set gridSegments_dcopf(linksModel,transport_techs,gridSegments);
gridSegments_dcopf(linksModelToCalc,transport_techs,gridSegments)
    $transport_gridSegments(linksModelToCalc,transport_techs,gridSegments,"useDCopf")
$iftheni.opfmethod %opfmethod%==disable
    = no;
$else.opfmethod
    = yes;
$endif.opfmethod

* Ensure each grid segment uses exactly one commodity
parameter checkGridSegmentCommodities(gridSegments);
checkGridSegmentCommodities(gridSegments)
    = sum (commodity$(sum((linksModelToCalc,transport_techs,vintage)
                            $( transport_coefficient(transport_techs,vintage,commodity,"coefficient") > 0
                                and gridSegments_dcopf(linksModelToCalc,transport_techs,gridSegments)) , 1) > 0), 1);

parameter transport_incidenceSegments(nodesModel,linksModel,years,gridSegments);
transport_incidenceSegments(nodesModelToCalc,linksModelToCalc,yearsToCalc,gridSegments)
    $(sum((transport_techs,vintage)$(transport_usedTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
                                        and gridSegments_dcopf(linksModelToCalc,transport_techs,gridSegments)
                                        and transport_incidenceModel(nodesModelToCalc,linksModelToCalc) <> 0), 1) > 0)
    = transport_incidenceModel(nodesModelToCalc,linksModelToCalc);


$onVerbatim
$iftheni.opfmethod %opfmethod%==kirchhoff
$offVerbatim

* Generate cycles based on the network for the Kirchhoff approach
parameter transport_Cmat(cycles,linksModel,years,gridSegments);
embeddedCode Python:
    try:
        from miso.pytools.transport import build_cmat
    except ImportError:
        from sys import path
        model_dir = Path(r'%modeldir% '.strip()).as_posix()
        if model_dir not in path:
            path.append(model_dir)
        from pytools.transport import build_cmat

    inc = gams.get("transport_incidenceSegments")
    C_mat = build_cmat(inc)
    gams.set("transport_Cmat", C_mat)
endEmbeddedCode transport_Cmat

$onVerbatim
$endif.opfmethod
$offVerbatim

scalar transport_enableMIP;
transport_enableMIP = sum(transport_usedTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)$transport_techParam(transport_techs,vintage,"mipLines"), 1 );


* ==== definition of variables ====

* Initialise Variables for UnitBuild and UnitDecom (necessary for pathOpt fixing)
transport_linesBuild.l(linksModel,years,transport_techs,vintage) = 0;
transport_linesBuild.l(linksModel,years,transport_techs,vintage)
        $transport_availTech(linksModel,years,transport_techs,vintage)
    = transport_linesParam(linksModel,years,transport_techs,"linesBuild");
transport_linesBuild.lo(linksModel,yearsToCalc,transport_techs,vintage) 
    $transport_availTech(linksModel,yearsToCalc,transport_techs,vintage)
    = transport_linesParam(linksModel,yearsToCalc,transport_techs,'linesBuild');
transport_linesBuild.fx(linksModel,years,transport_techs,vintage)
        $transport_linesParam(linksModel,years,transport_techs,"noExpansion")
    = transport_linesBuild.l(linksModel,years,transport_techs,vintage);

transport_linesDecom.l(linksModel,years,transport_techs,vintage)
    = sum(years_a$(years_a.val <= years.val - transport_techParam(transport_techs,vintage,'LifeTime')),
        transport_linesBuild.l(linksModel,years_a,transport_techs,vintage));
transport_linesDecom.l(linksModel,years,transport_techs,vintage)
    = transport_linesDecom.l(linksModel,years,transport_techs,vintage)
    - sum(years_a$(years_a.val < years.val),
        transport_linesDecom.l(linksModel,years_a,transport_techs,vintage));
transport_linesDecom.l(linksModel,years,transport_techs,vintage)
    $(transport_linesDecom.l(linksModel,years,transport_techs,vintage) < 0) = 0;


* Fix all flow against if only flowUnidirectional is allowed

* TODO: check if links were flipped during calculation of incidence matrix
* transport_flowAgainst.fx(timeModel,linksModel,years,transport_techs,vintage)
*     $( transport_usedTech(linksModel,years,transport_techs,vintage)
*         and transport_techParam(transport_techs,vintage,"flowUnidirectional") )
*     = 0;


* ==== declaration of equations ====

equations
  Eq_transport_linesBalance(linksModel,years,transport_techs,vintage
    ) "Ensures the lines balance over the planning period."
  Eq_transport_linesFixedDecom(linksModel,years,transport_techs,vintage
    ) "Restricts the fixed decommissioning of lines over the planning period."
  Eq_transport_linesFreeDecom(linksModel,years,transport_techs,vintage
    ) "Restricts the free decommissioning of lines over the planning period."
  Eq_transport_linesUpperLimit(linksModel,years,transport_techs
    ) "Upper bound for the total number of lines."
  Eq_transport_linesLowerLimit(linksModel,years,transport_techs
    ) "Lower bound for the total number of lines."
  Eq_transport_linesTotalMIP(linksModel,years,transport_techs,vintage
    ) "Fixes the total number of lines to the corresponding integer variable."

  Eq_transport_flowAlongUpperLimit(timeModel,linksModel,years,transport_techs,vintage
    ) "Upper bound for the flow along the lines."
  Eq_transport_flowAgainstUpperLimit(timeModel,linksModel,years,transport_techs,vintage
    ) "Upper bound for the total flow."
  Eq_transport_dcopf_angleFlows(timeModel,linksModel,years,gridSegments
    )
  Eq_transport_dcopf_cycleFlows(timeModel,years,cycles,gridSegments
    )
  ;


* ==== equation definition ====
* // ## Equations
* // ### Transport Lines Balance
* // Ensures that the transport between nodes is balanced.
* // {Eq_transport_linesBalance} 
Eq_transport_linesBalance(linksModelToCalc,years,transport_techs,vintage)
    $(transport_usedTech(linksModelToCalc,years,transport_techs,vintage)
        or transport_usedTech(linksModelToCalc,years-1,transport_techs,vintage))
    ..
    transport_linesTotal(linksModelToCalc,years,transport_techs,vintage)
    =e=
    transport_linesTotal(linksModelToCalc,years-1,transport_techs,vintage)
        $(transport_usedTech(linksModelToCalc,years-1,transport_techs,vintage)
            or transport_usedTech(linksModelToCalc,years-1,transport_techs,vintage))
  + transport_linesBuild(linksModelToCalc,years,transport_techs,vintage)
        $transport_availTech(linksModelToCalc,years,transport_techs,vintage)
    - transport_linesDecom(linksModelToCalc,years,transport_techs,vintage)
        $(transport_usedTech(linksModelToCalc,years,transport_techs,vintage)
            or transport_usedTech(linksModelToCalc,years-1,transport_techs,vintage));

* Eq_transport_linesBalance(linksModelToCalc,yearsSel,transport_techs,vintage)
*     $transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
*     ..
*     transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
*     =e=
*     sum(years$(years.val <= yearsSel.val
*             and years.val > yearsSel.val - transport_techParam(transport_techs,vintage,'LifeTime')),
*         transport_linesBuild(linksModelToCalc,years,transport_techs,vintage)
*             $transport_availTech(linksModelToCalc,years,transport_techs,vintage))
*     - sum(years$(years.val <= yearsSel.val
*             and years.val > yearsSel.val - transport_techParam(transport_techs,vintage,'LifeTime')),
*         transport_linesDecom(linksModelToCalc,years,transport_techs,vintage)
*             $transport_usedTech(linksModelToCalc,years,transport_techs,vintage));

* // ### Transport Lines Fixed Decommissioning
* // Balances fixed line decommissioning.
* // {Eq_transport_linesFixedDecom}             
Eq_transport_linesFixedDecom(linksModelToCalc,yearsSel(years),transport_techs,vintage)
    $((transport_usedTech(linksModelToCalc,years,transport_techs,vintage)
        or transport_usedTech(linksModelToCalc,years-1,transport_techs,vintage))
        and not transport_techParam(transport_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years_a$(years_a.val <= years.val - transport_techParam(transport_techs,vintage,'LifeTime')),
        transport_linesBuild(linksModelToCalc,years_a,transport_techs,vintage)
            $transport_availTech(linksModelToCalc,years_a,transport_techs,vintage))
    =e=
    sum(years_a$(years_a.val <= years.val),
        transport_linesDecom(linksModelToCalc,years_a,transport_techs,vintage)
            $(transport_usedTech(linksModelToCalc,years_a,transport_techs,vintage)
                or transport_usedTech(linksModelToCalc,years_a-1,transport_techs,vintage)));

* // ### Transport Lines Free Decommissioning
* // Balances free line decommissioning.
* // {Eq_transport_linesFreeDecom}   
Eq_transport_linesFreeDecom(linksModelToCalc,yearsSel(years),transport_techs,vintage)
    $((transport_usedTech(linksModelToCalc,years,transport_techs,vintage)
        or transport_usedTech(linksModelToCalc,years-1,transport_techs,vintage))
        and transport_techParam(transport_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years_a$(years_a.val <= years.val - transport_techParam(transport_techs,vintage,'LifeTime')),
        transport_linesBuild(linksModelToCalc,years_a,transport_techs,vintage)
            $transport_availTech(linksModelToCalc,years_a,transport_techs,vintage))
    =l=
    sum(years_a$(years_a.val <= years.val),
        transport_linesDecom(linksModelToCalc,years_a,transport_techs,vintage)
            $(transport_usedTech(linksModelToCalc,years_a,transport_techs,vintage)
                or transport_usedTech(linksModelToCalc,years_a-1,transport_techs,vintage)));

* // ### Transport Lines Lower Limit
* // Ensures line capacity lower limits.
* // {Eq_transport_linesLowerLimit}   
Eq_transport_linesLowerLimit(linksModelToCalc,yearsSel,transport_techs)
    $(transport_linesParam(linksModelToCalc,yearsSel,transport_techs,'linesLowerLimit') > 0 )
    ..
    sum(vintage$transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage),
        transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage))
    =g=
    transport_linesParam(linksModelToCalc,yearsSel,transport_techs,"linesLowerLimit");

* // ### Transport Lines Upper Limit
* // Ensures line capacity upper limits.
* // {Eq_transport_linesUpperLimit}   
Eq_transport_linesUpperLimit(linksModelToCalc,yearsSel,transport_techs)
    $(transport_linesParam(linksModelToCalc,yearsSel,transport_techs,'linesUpperLimit') >= 0 
        and transport_linesParam(linksModelToCalc,yearsSel,transport_techs,'linesUpperLimit') < +inf )
    ..
    sum(vintage$transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage),
        transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage))
    =l=
    transport_linesParam(linksModelToCalc,yearsSel,transport_techs,"linesUpperLimit");

* // ### Transport Lines Total MIP
* // Ensures number of MIP lines.
* // {Eq_transport_linesTotalMIP}   
Eq_transport_linesTotalMIP(linksModelToCalc,yearsSel,transport_techs,vintage)
    $(transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
        and transport_techParam(transport_techs,vintage,"mipLines"))
    ..
    transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
    =e=
    transport_linesTotal_MIP(linksModelToCalc,yearsSel,transport_techs,vintage);

* // ### Transport Lines Flow Along Upper Limit
* // Ensures lines flow along upper limit.
* // {Eq_transport_flowAlongUpperLimit}   
Eq_transport_flowAlongUpperLimit(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
    $transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
    ..
    transport_flowAlong(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
    =l=
    transport_techParam(transport_techs,vintage,"flowUpperLimit")
    * transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
$iftheni.functionality %method%==resilience
    * (1 - transport_outageProfileSel(linksModelToCalc,yearsSel,transport_techs,timeModelSel))
$endif.functionality
    ;

* // ### Transport Lines Flow Against Upper Limit
* // Ensures lines flow against upper limit.
* // {Eq_transport_flowAgainstUpperLimit}   
Eq_transport_flowAgainstUpperLimit(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
    $transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
    ..
    transport_flowAgainst(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
    =l=
    transport_techParam(transport_techs,vintage,"flowUpperLimit")
    * transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
$iftheni.functionality %method%==resilience
    * (1 - transport_outageProfileSel(linksModelToCalc,yearsSel,transport_techs,timeModelSel))
$endif.functionality
    ;

set transport_usedOpf(linksModel,years,gridSegments,transport_techs,vintage);
transport_usedOpf(linksModel,yearsToCalc,gridSegments,transport_techs,vintage)
    $(transport_usedTech(linksModel,yearsToCalc,transport_techs,vintage)
        and gridSegments_dcopf(linksModel,transport_techs,gridSegments))
    = yes;

set transport_usedOpfLines(linksModel,years,gridSegments);
option transport_usedOpfLines < transport_usedOpf;

set transport_usedOpfSegments(years,gridSegments);
option transport_usedOpfSegments < transport_usedOpf;

$onVerbatim
$iftheni.opfmethod %opfmethod%==kirchhoff
$offVerbatim
* // ### Transport DC optimal flow cycle flows
* // Optimal flow cycles.
* // {Eq_transport_dcopf_cycleFlows}   
Eq_transport_dcopf_cycleFlows(timeModelSel,yearsSel,cycles,gridSegments)
    $transport_usedOpfSegments(yearsSel,gridSegments)
    ..
    sum ((linksModelToCalc,transport_techs,vintage)
            $transport_usedOpf(linksModelToCalc,yearsSel,gridSegments,transport_techs,vintage),
        transport_Cmat(cycles,linksModelToCalc,yearsSel,gridSegments)
        * transport_dcopf_Xtech(linksModelToCalc,yearsSel,transport_techs,vintage,gridSegments)
        * (transport_flowAlong(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
            - transport_flowAgainst(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)) )
    =e=
    0;

$onVerbatim
$elseifi.opfmethod %opfmethod%==angle
$offVerbatim
* // ### Transport DC optimal flow angle flows
* // Angle flows.
* // {Eq_transport_dcopf_cycleFlows}   
Eq_transport_dcopf_angleFlows(timeModelSel,linksModelToCalc,yearsSel,gridSegments)
    $transport_usedOpfLines(linksModelToCalc,yearsSel,gridSegments)
    ..
    sum ((transport_techs,vintage)
            $transport_usedOpf(linksModelToCalc,yearsSel,gridSegments,transport_techs,vintage),
        ( transport_flowAlong(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
            - transport_flowAgainst(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage) )
        * transport_dcopf_Xtech(linksModelToCalc,yearsSel,transport_techs,vintage,gridSegments) )
    =e=
    sum ( nodesModelSel,
        - transport_incidenceModel(nodesModelSel,linksModelToCalc)
        * transport_dcopf_voltageAngle(timeModelSel,nodesModelSel,yearsSel,gridSegments));
$onVerbatim
$endif.opfmethod
$offVerbatim


* ==== model definition ====

Model M_core_transport
/
  Eq_transport_linesBalance
  Eq_transport_linesFixedDecom
  Eq_transport_linesFreeDecom
  Eq_transport_linesLowerLimit
  Eq_transport_linesUpperLimit
  Eq_transport_linesTotalMIP
  Eq_transport_flowAlongUpperLimit
  Eq_transport_flowAgainstUpperLimit
$onVerbatim
$iftheni.opfmethod %opfmethod%==kirchhoff
$offVerbatim
  Eq_transport_dcopf_cycleFlows
$onVerbatim
$elseifi.opfmethod %opfmethod%==angle
$offVerbatim
  Eq_transport_dcopf_angleFlows
$onVerbatim
$endif.opfmethod
$offVerbatim
/;
