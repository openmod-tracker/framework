$onVerbatim
$if not set opfmethod        $setglobal opfmethod         kirchhoff 
$if not set aggregatelinks   $setglobal aggregatelinks    1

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
set pc_transport_linesParam
    /
    linesBuild          "Exogenous given lines to be built in a given year",
    linesLowerLimit     "Lower limit on total lines for all vintage classes",
    linesUpperLimit     "Upper limit on total number of lines of all vintage classes",
    linesDelta          "Maximum allowed delta of lines per year",
    optimize            "Allow additional investments",
    fixExpansion        "Prevent expansion beyond exogenous capacity expansion.",
    circuits            "Number of electrical circuits used for DC-opf reactance calculation"
    /;
table transport_linesParamIn(linksData,years,transport_techs,pc_transport_linesParam)
$onDelim
$if exist %gams.scrDir%/transport_linesParam.csv $include %gams.scrDir%/transport_linesParam.csv
$offDelim
$if not exist %gams.scrDir%/transport_linesParam.csv $log "No bounds for transport lines included"
;

set pc_transport_techParam
    /
    lifeTime            "Technical lifetime of the unit for calculating decommissioning.",
    freeDecom           "Allow decommissioning of the unit before the end of the technical life time.",
    mipLines            "Model the lines of the technology as integer values.",
    flowUnidirectional  "Allow lines to be used in only one direction (start to end)",
    flowLowerLimit      "Lower limit for the flow factor per line.",
    flowUpperLimit      "Upper limit for the flow factor per line."
    /;
table transport_techParam(transport_techs,vintage,pc_transport_techParam)
$onDelim
$if exist %gams.scrDir%/transport_techParam.csv $include %gams.scrDir%/transport_techParam.csv
$offDelim
$if not exist %gams.scrDir%/transport_techParam.csv $log "No technology parameters for transport lines included"
;

set pc_transport_coefficient
    /
    coefficient         "Coefficient for maximum commodity flow per line."
    size                "Deprecated with 0.2.0: Rated capacity and commodity per line."
    fixedLoss           "Deprecated with 0.2.0: Fixed loss per line independent of line length."
    /;
table transport_coefficient(transport_techs,vintage,commodity,pc_transport_coefficient)
$ondelim
$if exist %gams.scrDir%/transport_coefficient.csv $include %gams.scrDir%/transport_coefficient.csv
$if not exist %gams.scrDir%/transport_coefficient.csv $if exist %gams.scrDir%/transport_sizeParam.csv $include %gams.scrDir%/transport_sizeParam.csv
$if not exist %gams.scrDir%/transport_coefficient.csv $if exist %gams.scrDir%/transport_sizeParam.csv $log "Project is still using the old file name transport_sizeParam.dat, please change it to transport_coefficient.dat in the future"
$offdelim
$if not exist %gams.scrDir%/transport_coefficient.csv $log "No coefficients for maximum commodity flow included"
;

set pc_transport_coefPerFlow
    /
    coefPerFlow         "Coefficients for losses and gains per flow."
    /;
table transport_coefPerFlow(transport_techs,vintage,commodity,pc_transport_coefPerFlow)
$ondelim
$if exist %gams.scrDir%/transport_coefPerFlow.csv $include %gams.scrDir%/transport_coefPerFlow.csv
$offdelim
$if not exist %gams.scrDir%/transport_coefPerFlow.csv $log "No coefficients for losses and gains per flow included"
;

set pc_transport_coefPerDistance
    /
    coefPerDistance     "Coefficients for losses and gains per flow times distance."
    /;
table transport_coefPerDistance(transport_techs,vintage,commodity,distanceType,pc_transport_coefPerDistance)
$ondelim
$if exist %gams.scrDir%/transport_coefPerDistance.csv $include %gams.scrDir%/transport_coefPerDistance.csv
$offdelim
$if not exist %gams.scrDir%/transport_coefPerDistance.csv $log "No coefficients for losses and gains per flow times distance included"
;

set pc_transport_reactPerDistance
    /
    reactPerDistance    "Electrical reactance for per distance."
    /;
table transport_reactPerDistance(transport_techs,vintage,distanceType,pc_transport_reactPerDistance)
$ondelim
$if exist %gams.scrDir%/transport_reactPerDistance.csv $include %gams.scrDir%/transport_reactPerDistance.csv
$offdelim
$if not exist %gams.scrDir%/transport_reactPerDistance.csv $log "No coefficients for losses and gains per flow times distance included"
;

set pc_transport_lossParam 
    /
    specLoss            "Deprecated with 0.2.0: Length specific loss per technology and distance type."
    specReactance       "Deprecated with 0.2.0: Length specific reactance per technology and distance type."
    /;
table transport_lossParam(transport_techs,vintage,distanceType,pc_transport_lossParam)
$onDelim
$if exist %gams.scrDir%/transport_lossParam.csv $include %gams.scrDir%/transport_lossParam.csv
$offDelim
$if not exist %gams.scrDir%/transport_lossParam.csv $log "No losses per distance for transport lines included"
;

set pc_transport_linkStartEnd
    /
    start               "Region where the link connection starts"
    end                 "Region where the link connection ends"
    /;
table transport_linkStartEndLoad(linksData,nodesData,pc_transport_linkStartEnd)
$onDelim
$if exist %gams.scrDir%/transport_linkStartEnd.csv $include %gams.scrDir%/transport_linkStartEnd.csv
$offDelim
$if not exist %gams.scrDir%/transport_linkStartEnd.csv $log "No start-end mapping for transport lines included - this deactivates all transport lines!"
;
parameter transport_linkStartEndIn(nodesData,linksData,pc_transport_linkStartEnd);
option transport_linkStartEndIn < transport_linkStartEndLoad;


set pc_transport_distanceParam
    /
    distance            "Physical distance between two regions"
    /;
table transport_distanceParamIn(linksData,distanceType,pc_transport_distanceParam)
$onDelim
$if exist %gams.scrDir%/transport_distanceParam.csv $include %gams.scrDir%/transport_distanceParam.csv
$offDelim
$if not exist %gams.scrDir%/transport_distanceParam.csv $log "No distances for transport lines included"
;


set pc_transport_gridSegments
    /
    useDCopf            "Use DC optimal power flow for the grid segment with all contained link and transport technology combinations"
    /;
table transport_gridSegmentsLoad(gridSegments,linksData,transport_techs,pc_transport_gridSegments)
$onDelim
$if exist %gams.scrDir%/transport_gridSegments.csv $include %gams.scrDir%/transport_gridSegments.csv
$offDelim
$if not exist %gams.scrDir%/transport_gridSegments.csv $log "No grid segements for transport lines included"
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


* ==== spatial aggregation ====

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
$if exist %gams.scrDir%/transport_outageProfile.csv $include %gams.scrDir%/transport_outageProfile.csv
$if not exist %gams.scrDir%/transport_outageProfile.csv $if exist %gams.scrDir%/transport_linesFunctionalityParam.csv $include %gams.scrDir%/transport_linesFunctionalityParam.csv
$if not exist %gams.scrDir%/transport_outageProfile.csv $if exist %gams.scrDir%/transport_linesFunctionalityParam.csv $log "Project is still using the old file name transport_linesFunctionalityParam.dat, please change it to transport_outageProfile.dat in the future."
$offdelim
$if not exist %gams.scrDir%/transport_outageProfile.csv $if not exist %gams.scrDir%/transport_linesFunctionalityParam.csv $log "No coefficients for transport line outages included."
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
transport_usedTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
    $(vintage.val <= yearsToCalc.val
        and yearsToCalc.val <= smax(years$transport_availTech(linksModelToCalc,years,transport_techs,vintage),
                                            years.val + transport_techParam(transport_techs,vintage,"lifeTime"))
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

if( sum(gridSegments_dcopf(linksModelToCalc,transport_techs,gridSegments), 1) > 0,
embeddedCode Python:
    import numpy as np
    import pandas as pd
    import networkx as nx
    idx = pd.IndexSlice

    inc = gams.get("transport_incidenceSegments")
    df = pd.DataFrame(inc)
    df.index = pd.MultiIndex.from_tuples(df[0]).swaplevel(i=0, j=1)
    df = df[1].reset_index().replace({-1:"start", 1:"end"})
    df = df.set_index(["level_2", "level_3", "level_0", 1]).unstack()
    df.columns = df.columns.get_level_values(1)

    C_mat = []
    for year in (list(set(df.index.get_level_values(0)))):
        for seg in (list(set(df.index.get_level_values(1)))):
            df_seg = df.loc[idx[year,seg,:], idx[:]]
            network = nx.from_pandas_edgelist(df_seg, source="start", target="end")
            network_d = nx.from_pandas_edgelist(df_seg, source="start", target="end", create_using=nx.DiGraph)
            cycles = list(nx.minimum_cycle_basis(network)) # We want the least amount of edges

            for i, c in enumerate(cycles): 
                c_o = sorted(nx.find_cycle(network_d.subgraph(c), orientation="ignore")) 
                for j in c_o: 
                    e = str(df_seg[np.logical_and.reduce([df_seg["start"].isin(j[0:2]), df_seg["end"].isin(j[0:2])])].index.values[0][2]) 
                    if c_o[0][2] == 'forward':
                        C_mat.append((("c{}".format(i+1), e, year, seg), +1 if j[2] == 'forward' else -1))
                    else:
                        C_mat.append((("c{}".format(i+1), e, year, seg), +1 if j[2] != 'forward' else -1))

    gams.set("transport_Cmat", C_mat)
endEmbeddedCode transport_Cmat
);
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
transport_linesBuild.l(linksModel,years,transport_techs,vintage)
        $(transport_availTech(linksModel,years,transport_techs,vintage)
            and transport_techParam(transport_techs,vintage,"mipLines"))
    = floor(transport_linesParam(linksModel,years,transport_techs,"linesBuild"));
transport_linesBuild.fx(linksModel,years,transport_techs,vintage)
        $transport_linesParam(linksModel,years,transport_techs,"fixExpansion")
    = transport_linesBuild.l(linksModel,years,transport_techs,vintage);
transport_linesDecom.l(linksModel,years,transport_techs,vintage) = 0;

transport_linesTotal_MIP.up(linksModel,years,transport_techs,vintage)
        $(transport_usedTech(linksModel,years,transport_techs,vintage)
            and transport_techParam(transport_techs,vintage,"mipLines"))
    = transport_linesParam(linksModel,years,transport_techs,"linesUpperLimit");


* Fix all flow against if only flowUnidirectional is allowed 

* TODO: check if links were flipped during calculation of incidence matrix
transport_flowAgainst.fx(timeModel,linksModel,years,transport_techs,vintage)
    $( transport_usedTech(linksModel,years,transport_techs,vintage)
        and transport_techParam(transport_techs,vintage,"flowUnidirectional") )
    = 0;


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
  Eq_transport_linesFixedLimit(linksModel,years,transport_techs
    ) "Fixed bound for the total number of lines."
  Eq_transport_linesTotalMIP(linksModel,years,transport_techs,vintage
    ) "Fixes the total number of lines to the corresponding integer variable"

  Eq_transport_flowAlongUpperLimit(timeModel,linksModel,years,transport_techs,vintage
    ) "Upper bound for the flow along the lines."
  Eq_transport_flowAgainstUpperLimit(timeModel,linksModel,years,transport_techs,vintage
    ) "Upper bound for the  total flow."
  Eq_transport_dcopf_angleFlows(timeModel,linksModel,years,gridSegments
    )
  Eq_transport_dcopf_cycleFlows(timeModel,years,cycles,gridSegments
    )
  ;


* ==== equation definition ====

Eq_transport_linesBalance(linksModelToCalc,yearsSel,transport_techs,vintage)
    $transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
    ..
    transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
    =e=
     sum(years$(years.val <= yearsSel.val ),
        (  transport_linesBuild(linksModelToCalc,years,transport_techs,vintage)
                $transport_availTech(linksModelToCalc,years,transport_techs,vintage)
         - transport_linesDecom(linksModelToCalc,years,transport_techs,vintage)
                $transport_usedTech(linksModelToCalc,years,transport_techs,vintage)
          ));

Eq_transport_linesFixedDecom(linksModelToCalc,yearsSel,transport_techs,vintage)
    $( transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
        and not transport_techParam(transport_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - transport_techParam(transport_techs,vintage,'LifeTime')),
        transport_linesBuild(linksModelToCalc,years,transport_techs,vintage)
            $transport_availTech(linksModelToCalc,years,transport_techs,vintage))
    =e=
    sum(years$(years.val <= yearsSel.val),
        transport_linesDecom(linksModelToCalc,years,transport_techs,vintage)
            $transport_usedTech(linksModelToCalc,years,transport_techs,vintage));

Eq_transport_linesFreeDecom(linksModelToCalc,yearsSel,transport_techs,vintage)
    $( transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
        and transport_techParam(transport_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - transport_techParam(transport_techs,vintage,'LifeTime')),
        transport_linesBuild(linksModelToCalc,years,transport_techs,vintage)
            $transport_availTech(linksModelToCalc,years,transport_techs,vintage))
    =l=
    sum(years$(years.val <= yearsSel.val),
        transport_linesDecom(linksModelToCalc,years,transport_techs,vintage)
            $transport_usedTech(linksModelToCalc,years,transport_techs,vintage));


Eq_transport_linesLowerLimit(linksModelToCalc,yearsSel,transport_techs)
    $(transport_linesParam(linksModelToCalc,yearsSel,transport_techs,'linesLowerLimit') > 0 
        and transport_linesParam(linksModelToCalc,yearsSel,transport_techs,'linesLowerLimit')
            <> transport_linesParam(linksModelToCalc,yearsSel,transport_techs,'linesUpperLimit'))
    ..
    sum(vintage$transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage),
        transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage))
    =g=
    transport_linesParam(linksModelToCalc,yearsSel,transport_techs,"linesLowerLimit");

Eq_transport_linesUpperLimit(linksModelToCalc,yearsSel,transport_techs)
    $(transport_linesParam(linksModelToCalc,yearsSel,transport_techs,'linesUpperLimit') >= 0 
        and transport_linesParam(linksModelToCalc,yearsSel,transport_techs,'linesUpperLimit') < +inf
        and transport_linesParam(linksModelToCalc,yearsSel,transport_techs,'linesUpperLimit')
            <> transport_linesParam(linksModelToCalc,yearsSel,transport_techs,'linesLowerLimit'))
    ..
    sum(vintage$transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage),
        transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage))
    =l=
    transport_linesParam(linksModelToCalc,yearsSel,transport_techs,"linesUpperLimit");
    
Eq_transport_linesFixedLimit(linksModelToCalc,yearsSel,transport_techs)
    $(transport_linesParam(linksModelToCalc,yearsSel,transport_techs,'linesLowerLimit') 
        = transport_linesParam(linksModelToCalc,yearsSel,transport_techs,'linesUpperLimit') )
    ..
    sum(vintage$transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage),
        transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage))
    =e=
    transport_linesParam(linksModelToCalc,yearsSel,transport_techs,"linesUpperLimit");

Eq_transport_linesTotalMIP(linksModelToCalc,yearsSel,transport_techs,vintage)
    $(transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
        and transport_techParam(transport_techs,vintage,"mipLines"))
    ..
    transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
    =e=
    transport_linesTotal_MIP(linksModelToCalc,yearsSel,transport_techs,vintage);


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

$onVerbatim
$iftheni.opfmethod %opfmethod%==kirchhoff
$offVerbatim
Eq_transport_dcopf_cycleFlows(timeModelSel,yearsSel,cycles,gridSegments)
    $(sum((linksModelToCalc,transport_techs,vintage)$(transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                and gridSegments_dcopf(linksModelToCalc,transport_techs,gridSegments)), 1) > 0)
    ..
    sum ((linksModelToCalc,transport_techs,vintage)
            $(transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                and gridSegments_dcopf(linksModelToCalc,transport_techs,gridSegments)),
        transport_Cmat(cycles,linksModelToCalc,yearsSel,gridSegments)
        * transport_dcopf_Xtech(linksModelToCalc,yearsSel,transport_techs,vintage,gridSegments)
        * (transport_flowAlong(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
            - transport_flowAgainst(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)) )
    =e=
    0;

$onVerbatim
$elseifi.opfmethod %opfmethod%==angle
$offVerbatim
Eq_transport_dcopf_angleFlows(timeModelSel,linksModelToCalc,yearsSel,gridSegments)
    $(sum((transport_techs,vintage)$(transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                and gridSegments_dcopf(linksModelToCalc,transport_techs,gridSegments)), 1) > 0)
    ..
    sum ((transport_techs,vintage,commodity)
            $(transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                and gridSegments_dcopf(linksModelToCalc,transport_techs,gridSegments)),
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
  Eq_transport_linesFixedLimit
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
