* SPDX-FileCopyrightText: Copyright (c) 2023 German Aerospace Center (DLR)
* SPDX-License-Identifier: BSD-3-Clause

* // # core_transport
* // The equations in this file describe the commodity transport in the model.

* // ## Variables
* // {special_table_transport_variables}
$onVerbatim
$if not set opfmethod        $setglobal opfmethod         angle

$iftheni.opfmethod %opfmethod%==kirchhoff
$log Transport: Using Kirchhoff DC optimal power flow
$elseifi.opfmethod %opfmethod%==angle
$log Transport: Using voltage angle based DC optimal power flow
$elseifi.opfmethod %opfmethod%==disable
$log Transport: Using DC transport instead of DC optimal power flow
$else.opfmethod
$abort Transport: No valid DC optimal power flow method
$endif.opfmethod
$offVerbatim

$offListing
$onEmpty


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

* The table headers in the parameter input sets represent the following:
* "Title | Description| Constraints | Type |  Units | Ontology"

* // ## Input Files
** // INPUT: transport_linesParam | IAO:0000100:data set
* // ### transport_linesParam
* // Title: Transport Lines Parameters
* // Description: Transport line parameters describe the lines building and decommissioning of transport lines.
* // {table_transport_linesParam}
set pc_transport_linesParam
    /
    linesBuild          "Lines build | Exogenously given lines to be built in a given year | minimum:0;lessThan:['linesUpperLimit'] | number | {capacity} | OEO_00010257:power capacity"
    linesLowerLimit     "Lines lower limit | Lower limit on total lines for all vintage classes | minimum:0;lessThan:['linesBuild','linesUpperLimit'] | number | {capacity} | OEO_00000104:constraint"
    linesUpperLimit     "Lines upper limit | Upper limit on total number of lines of all vintage classes | minimum:0;default:'inf' | number | {capacity} | OEO_00000104:constraint"
    linesDelta          "Lines delta | Maximum allowed delta of lines per year | minimum:0 | number | {capacity} | OEO_00000104:constraint"
    limitFlows          "Limit the flows in either direction | If 1, apply flowAlongLimit or flowAgainstLimit or respective profiles |  | boolean | {none} | OEO_00000339:program parameter"
    flowAlongLimit      "Flow along limit | Upper limit for the flow along a link relative to its capacity | minimum:0 | number | {none} | OEO_00000104:constraint"
    flowAgainstLimit    "Flow against limit | Upper limit for the flow against a link relative to its capacity | minimum:0 | number | {none} | OEO_00000104:constraint"
    noExpansion         "Prevent expansion | Prevent expansion beyond exogenous capacity expansion | | boolean | {none} | OEO_00000339:program parameter"
    circuits            "Circuits | Number of electrical circuits used for DC-opf reactance calculation | minimum:0 | integer | {circuits} | MISSING_TERM:circuits"
    /;
table transport_linesParamIn(linksData,years,transport_techs,pc_transport_linesParam)
$onDelim
$if exist %gams.scrDir%/transport_linesparam.csv $include %gams.scrDir%/transport_linesparam.csv
$offDelim
$if not exist %gams.scrDir%/transport_linesparam.csv $log "No bounds for transport lines included"
;

** // INPUT: transport_flowProfile | IAO:0000100:data set
* // ### transport_flowProfile
* // Title: Line Specific Flow Profiles
* // Description: Profile for transport upper line flows along and against an edge.
* // {table_transport_flowProfile}
set pc_transport_flowProfile
    /
    along               "Flow along | Profile for the upper limit of a flow along a link relative to its capacity |"
    against             "Flow against | Profile for the upper limit of a flow against a link relative to its capacity |"
    /;

table transport_flowProfileLoad(linksData,years,transport_techs,pc_transport_flowProfile,timeData)
$onDelim
$if exist %gams.scrDir%/transport_flowprofile.csv $include %gams.scrDir%/transport_flowprofile.csv
$offDelim
$if not exist %gams.scrDir%/transport_flowprofile.csv $log "No profile for transport line flow limits included."
;
parameter transport_flowProfileIn(timeData,linksData,years,transport_techs,pc_transport_flowProfile);
option transport_flowProfileIn < transport_flowProfileLoad;
option clear = transport_flowProfileLoad;

** // INPUT: transport_techParam | IAO:0000100:data set
* // ### transport_techParam
* // Title: Transport Technology Parameters
* // Description: Transport tech parameters describe the operational properties of the transport lines.
* // {table_transport_techParam}
set pc_transport_techParam
    /
    lifeTime            "Technical lifetime | Technical life time of the unit for calculating decommissioning | minimum:0 | integer | {span} | OEO_00000339:operational life time"
    freeDecom           "Free decommissioning | Allow decommissioning of the unit before the end of the technical life time | | boolean | {none} | OEO_00000339:program parameter"
    mipLines            "MIP lines | Model the lines of the technology as integer values | | boolean | {none} | OEO_00000339:program parameter"
    flowUpperLimit      "Flow upper limit | Upper limit for the flow factor per line | minimum:0;default:'inf' | number | {none} | OEO_00000104:constraint"
    /;
table transport_techParam(transport_techs,vintage,pc_transport_techParam)
$onDelim
$if exist %gams.scrDir%/transport_techparam.csv $include %gams.scrDir%/transport_techparam.csv
$offDelim
$if not exist %gams.scrDir%/transport_techparam.csv $log "No technology parameters for transport lines included"
;

** // INPUT: transport_coefficient | IAO:0000100:data set
* // ### transport_coefficient
* // Title: Transport Coefficients
* // Description: Transport coefficients describe the flow properties of the transport lines.
* // {table_transport_coefficient}
set pc_transport_coefficient
    /
    coefficient         "Coefficient | Coefficient for maximum commodity flow per line | minimum:0 | number | {rate} | MISSING_TERM:transmission coefficient"
    size                "Capacity per line | Deprecated with 0.2.0: Rated capacity and commodity per line |"
    fixedLoss           "Fixed loss | Deprecated with 0.2.0: Fixed loss per line independent of line length |"
    /;
table transport_coefficient(transport_techs,vintage,commodity,pc_transport_coefficient)
$ondelim
$if exist %gams.scrDir%/transport_coefficient.csv $include %gams.scrDir%/transport_coefficient.csv
$if not exist %gams.scrDir%/transport_coefficient.csv $if exist %gams.scrDir%/transport_sizeparam.csv $include %gams.scrDir%/transport_sizeparam.csv
$if not exist %gams.scrDir%/transport_coefficient.csv $if exist %gams.scrDir%/transport_sizeparam.csv $log "Project is still using the old file name transport_sizeParam.dat, please change it to transport_coefficient.dat in the future."
$offdelim
$if not exist %gams.scrDir%/transport_coefficient.csv $log "No coefficients for maximum commodity flow included"
;

** // INPUT: transport_coefPerFlow | IAO:0000100:data set
* // ### transport_coefPerFlow
* // Title: Transport Coefficients per Flow
* // Description: Transport coefficients per flow describe the effect of flow events on transport lines.
* // {table_transport_coefPerFlow}
set pc_transport_coefPerFlow
    /
    coefPerFlow         "Coefficient per flow | Coefficients for losses and gains per flow | | number | {rate} | MISSING_TERM:transmission coefficient"
    /;
table transport_coefPerFlow(transport_techs,vintage,commodity,pc_transport_coefPerFlow)
$ondelim
$if exist %gams.scrDir%/transport_coefperflow.csv $include %gams.scrDir%/transport_coefperflow.csv
$offdelim
$if not exist %gams.scrDir%/transport_coefperflow.csv $log "No coefficients for losses and gains per flow included"
;

** // INPUT: transport_coefPerDistance | IAO:0000100:data set
* // ### transport_coefPerDistance
* // Title: Transport Coefficients per Distance
* // Description: Transport coefficients per distance describe the effect of flow events on transport lines as function of the distance.
* // {table_transport_coefPerDistance}
set pc_transport_coefPerDistance
    /
    coefPerDistance     "Coefficient per distance | Coefficients for losses and gains per flow times distance | | number | {rate} | OEO_00030019:process attribute"
    /;
table transport_coefPerDistance(transport_techs,vintage,commodity,distanceType,pc_transport_coefPerDistance)
$ondelim
$if exist %gams.scrDir%/transport_coefperdistance.csv $include %gams.scrDir%/transport_coefperdistance.csv
$offdelim
$if not exist %gams.scrDir%/transport_coefperdistance.csv $log "No coefficients for losses and gains per flow times distance included"
;

** // INPUT: transport_reactPerDistance | IAO:0000100:data set
* // ### transport_reactPerDistance
* // Title: Transport Reactacnce per Distance
* // Description: Transport reactance per distance can be given for electrical power lines.
* // {table_transport_reactPerDistance}
set pc_transport_reactPerDistance
    /
    reactPerDistance    "Reactance per distance | Electrical reactance per distance | | number | {rate} | OEO_00030019:process attribute"
    /;
table transport_reactPerDistance(transport_techs,vintage,distanceType,pc_transport_reactPerDistance)
$ondelim
$if exist %gams.scrDir%/transport_reactperdistance.csv $include %gams.scrDir%/transport_reactperdistance.csv
$offdelim
$if not exist %gams.scrDir%/transport_reactperdistance.csv $log "No electrical reactance per distance included"
;

** // INPUT: transport_lossParam | IAO:0000100:data set
* // ### transport_lossParam (deprecated)
* // Title: Transport Loss Parameters (Deprecated)
* // Description: Transport loss parameters describe length-specific losses per technology.
* // {table_transport_lossParam}
set pc_transport_lossParam
    /
    specLoss            "Specific loss | Deprecated with 0.2.0: Length-specific loss per technology and distance type |"
    specReactance       "Specific reactance | Deprecated with 0.2.0: Length-specific reactance per technology and distance type |"
    /;
table transport_lossParam(transport_techs,vintage,distanceType,pc_transport_lossParam)
$onDelim
$if exist %gams.scrDir%/transport_lossparam.csv $include %gams.scrDir%/transport_lossparam.csv
$offDelim
$if not exist %gams.scrDir%/transport_lossparam.csv $log "No losses per distance for transport lines included"
;

** // INPUT: transport_distanceParam | IAO:0000100:data set
* // ### transport_distanceParam
* // Title: Transport Distance Parameters
* // Description: Transport distance parameters define the length of transmission lines.
* // {table_transport_distanceParam}
set pc_transport_distanceParam
    /
    distance            "Distance | Physical distance between two regions | minimum:0 | number | {distance} | BFO_0000026:one-dimensional spatial region"
    /;
table transport_distanceParamIn(linksData,distanceType,pc_transport_distanceParam)
$onDelim
$if exist %gams.scrDir%/transport_distanceparam.csv $include %gams.scrDir%/transport_distanceparam.csv
$offDelim
$if not exist %gams.scrDir%/transport_distanceparam.csv $log "No distances for transport lines included"
;

** // INPUT: transport_gridSegments | IAO:0000100:data set
* // ### transport_gridSegments
* // Title: Transport Grid Segments
* // Description: Used to specify calculation method for certain grid segments.
* // {table_transport_gridSegments}
set pc_transport_gridSegments
    /
    useDCopf            "Use DC optimal power flow | Use DC optimal power flow for the grid segment with all contained link and transport technology combinations | | boolean | {none}| OEO_00000339:program parameter"
    /;
table transport_gridSegmentsLoad(gridSegments,linksData,transport_techs,pc_transport_gridSegments)
$onDelim
$if exist %gams.scrDir%/transport_gridsegments.csv $include %gams.scrDir%/transport_gridsegments.csv
$offDelim
$if not exist %gams.scrDir%/transport_gridsegments.csv $log "No grid segments for transport lines included"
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

* === modify transport_flowProfileIn vector to fill with default values, in case profile is not specified ===
transport_linesParamIn(linksData,years,transport_techs,"flowAlongLimit")
    $(not transport_linesParamIn(linksData,years,transport_techs,"limitFlows"))
    = 1;

transport_linesParamIn(linksData,years,transport_techs,"flowAgainstLimit")
    $(not transport_linesParamIn(linksData,years,transport_techs,"limitFlows"))
    = 1;

set transport_hasflowProfileIn(linksData,years,transport_techs,pc_transport_flowProfile);
option transport_hasflowProfileIn < transport_flowProfileIn;

transport_flowProfileIn(timeData,linksData,years,transport_techs,"along")
    $(not transport_hasflowProfileIn(linksData,years,transport_techs,"along"))
    = transport_linesParamIn(linksData,years,transport_techs,"flowAlongLimit");

transport_flowProfileIn(timeData,linksData,years,transport_techs,"against")
    $(not transport_hasflowProfileIn(linksData,years,transport_techs,"against"))
    = transport_linesParamIn(linksData,years,transport_techs,"flowAgainstLimit");

* // ## Load lines from gdx file
$iftheni.cfgdx not %capsfromgdx%==None
transport_linesParam(linksModel,years,transport_techs,"linesBuild")
  = sum(vintage,
        transport_lines(%selscen%linksModel,years,transport_techs,vintage,"build"));
transport_linesParam(linksModel,years,transport_techs,"linesUpperLimit")
  = sum(vintage,
        transport_lines(%selscen%linksModel,years,transport_techs,vintage,"total"));
transport_linesParam(linksModel,years,transport_techs,"linesLowerLimit")
  = transport_linesParam(linksModel,years,transport_techs,"linesUpperLimit");
transport_linesParam(linksModel,years,transport_techs,"noExpansion")
  = yes;
$endif.cfgdx

* === parameters for profile aggregation ===

set transport_finiteLineLimit(linksModel,years,transport_techs);
transport_finiteLineLimit(linksModelToCalc,yearsToCalc,transport_techs)
    = sum(linksData$links_aggregate(linksModelToCalc,linksData), transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit")) > 0
        and sum(linksData$links_aggregate(linksModelToCalc,linksData), transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit")) < inf;

set transport_infiniteLineLimit(linksModel,years,transport_techs);
transport_infiniteLineLimit(linksModelToCalc,yearsToCalc,transport_techs)
    = sum(linksData$links_aggregate(linksModelToCalc,linksData), transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit")) = inf;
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
    = (1 / sum(linksData
                $links_aggregate(linksModelToCalc,linksData),
            1 / ( sum(distanceType,
                        transport_distanceParamIn(linksData,distanceType,"distance")
                        * transport_reactPerDistance(transport_techs,vintage,distanceType,"reactPerDistance"))
                    / transport_linesParam(linksModelToCalc,yearsToCalc,transport_techs,"circuits"))));

set transport_hasflowProfile(linksModel,years,transport_techs,pc_transport_flowProfile);
transport_hasflowProfile(linksModelToCalc,yearsToCalc,transport_techs,pc_transport_flowProfile)
    = sum(linksData$links_aggregate(linksModelToCalc,linksData),
            transport_hasflowProfileIn(linksData,yearsToCalc,transport_techs,pc_transport_flowProfile));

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
        and transport_techParam(transport_techs,vintage_a,"lifeTime") > 0), vintage_a.val)) = yes;

* Technologies to optimize become unavailable if they have an linesUpperLimit of 0
transport_availTech(linksModelToCalc,years,transport_techs,vintage)
    $(yearsToCalc(years) and transport_linesParam(linksModelToCalc,years,transport_techs,"linesUpperLimit") = 0 ) = no;

* Technologies already built become unavailable if they have an linesBuild of 0
transport_availTech(linksModelToCalc,years,transport_techs,vintage)
    $( ( not yearsToCalc(years)) and transport_linesParam(linksModelToCalc,years,transport_techs,"linesBuild") = 0 ) = no;

* Used technologies are available technologies over their technical lifeTime
set transport_usedTech(linksModel,years,transport_techs,vintage);
transport_usedTech(linksModelToCalc,years,transport_techs,vintage)
    $(vintage.val <= years.val
        and years.val < smax(years_a$transport_availTech(linksModelToCalc,years_a,transport_techs,vintage),
                                years_a.val + transport_techParam(transport_techs,vintage,"lifeTime"))
        ) = yes;

* Technologies have to be decomissioned in the interval of first avail + lifetime to last avail + lifetime
set transport_decomTech(linksModel,years,transport_techs,vintage);
transport_decomTech(linksModel,years,transport_techs,vintage)
  $(sum(years_a$transport_usedTech(linksModel,years_a,transport_techs,vintage), 1)
    and sum(yearsToCalc
      $(sameas(years, yearsToCalc)
        and yearsToCalc.val >= smin(years_a$transport_availTech(linksModel,years_a,transport_techs,vintage), years_a.val) + transport_techParam(transport_techs,vintage,"lifeTime")
        and yearsToCalc.val <= smax(years_a$transport_availTech(linksModel,years_a,transport_techs,vintage), years_a.val) + transport_techParam(transport_techs,vintage,"lifeTime")), 1))
  = yes;

* Extend the decom frame to the year after the last year of usedTech
transport_decomTech(linksModel,yearsToCalc,transport_techs,vintage)
  $(transport_usedTech(linksModel,yearsToCalc-1,transport_techs,vintage)
    and transport_decomTech(linksModel,yearsToCalc-1,transport_techs,vintage))
  = yes;

parameter transport_flowProfile(timeModel,linksModel,years,transport_techs,vintage,pc_transport_flowProfile);

transport_flowProfile(timeModelToCalc,linksModelToCalc,yearsToCalc,transport_techs,vintage,"along")
    $transport_finiteLineLimit(linksModelToCalc,yearsToCalc,transport_techs)
    = (sum((timeData,linksData)$(timeMapping(timeData,timeModelToCalc)
                    and links_aggregate(linksModelToCalc,linksData)
                    and transport_incidenceData_flip(linksData) = -1),
            transport_flowProfileIn(timeData,linksData,yearsToCalc,transport_techs,"along")
            * transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit"))
        + sum((timeData,linksData)$(timeMapping(timeData,timeModelToCalc)
                    and links_aggregate(linksModelToCalc,linksData)
                    and transport_incidenceData_flip(linksData) = 1),
            transport_flowProfileIn(timeData,linksData,yearsToCalc,transport_techs,"against")
            * transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit"))
        / timeLength(timeModelToCalc))
    / sum(linksData$links_aggregate(linksModelToCalc,linksData),
            transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit"));

transport_flowProfile(timeModelToCalc,linksModelToCalc,yearsToCalc,transport_techs,vintage,"against")
    $transport_finiteLineLimit(linksModelToCalc,yearsToCalc,transport_techs)
    = (sum((timeData,linksData)$(timeMapping(timeData,timeModelToCalc)
                    and links_aggregate(linksModelToCalc,linksData)
                    and transport_incidenceData_flip(linksData) = -1),
            transport_flowProfileIn(timeData,linksData,yearsToCalc,transport_techs,"against")
            * transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit"))
        + sum((timeData,linksData)$(timeMapping(timeData,timeModelToCalc)
                    and links_aggregate(linksModelToCalc,linksData)
                    and transport_incidenceData_flip(linksData) = 1),
            transport_flowProfileIn(timeData,linksData,yearsToCalc,transport_techs,"along")
            * transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit"))
        / timeLength(timeModelToCalc))
    / sum(linksData$links_aggregate(linksModelToCalc,linksData),
            transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit"));

transport_flowProfile(timeModelToCalc,linksModelToCalc,yearsToCalc,transport_techs,vintage,"along")
    $transport_infiniteLineLimit(linksModelToCalc,yearsToCalc,transport_techs)
    = (sum((timeData,linksData)$(timeMapping(timeData,timeModelToCalc)
                    and links_aggregate(linksModelToCalc,linksData)
                    and transport_incidenceData_flip(linksData) = -1
                    and transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit") = inf ),
            transport_flowProfileIn(timeData,linksData,yearsToCalc,transport_techs,"along"))
        + sum((timeData,linksData)$(timeMapping(timeData,timeModelToCalc)
                    and links_aggregate(linksModelToCalc,linksData)
                    and transport_incidenceData_flip(linksData) = 1
                    and transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit") = inf ),
            transport_flowProfileIn(timeData,linksData,yearsToCalc,transport_techs,"against"))
        / timeLength(timeModelToCalc))
    / sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                    and transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit") = inf ),
            1);

transport_flowProfile(timeModelToCalc,linksModelToCalc,yearsToCalc,transport_techs,vintage,"against")
    $transport_infiniteLineLimit(linksModelToCalc,yearsToCalc,transport_techs)
    = (sum((timeData,linksData)$(timeMapping(timeData,timeModelToCalc)
                    and links_aggregate(linksModelToCalc,linksData)
                    and transport_incidenceData_flip(linksData) = -1
                    and transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit") = inf ),
            transport_flowProfileIn(timeData,linksData,yearsToCalc,transport_techs,"against"))
        + sum((timeData,linksData)$(timeMapping(timeData,timeModelToCalc)
                    and links_aggregate(linksModelToCalc,linksData)
                    and transport_incidenceData_flip(linksData) = 1
                    and transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit") = inf ),
            transport_flowProfileIn(timeData,linksData,yearsToCalc,transport_techs,"along"))
        / timeLength(timeModelToCalc))
    / sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                    and transport_linesParamIn(linksData,yearsToCalc,transport_techs,"linesUpperLimit") = inf ),
            1);
option clear = transport_flowProfileIn;

* Orientation of links affects the flowAlongLimit/flowAgainstLimit

transport_linesParam(linksModelToCalc,years,transport_techs,"flowAlongLimit")
    $transport_finiteLineLimit(linksModelToCalc,years,transport_techs)
    = (sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                     and transport_incidenceData_flip(linksData) = -1),
            transport_linesParamIn(linksData,years,transport_techs,"flowAlongLimit")
            * transport_linesParamIn(linksData,years,transport_techs,"linesUpperLimit"))
        + sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                        and transport_incidenceData_flip(linksData) = 1),
            transport_linesParamIn(linksData,years,transport_techs,"flowAgainstLimit")
            * transport_linesParamIn(linksData,years,transport_techs,"linesUpperLimit")))
    / sum(linksData$links_aggregate(linksModelToCalc,linksData),
            transport_linesParamIn(linksData,years,transport_techs,"linesUpperLimit"));

transport_linesParam(linksModelToCalc,years,transport_techs,"flowAgainstLimit")
    $transport_finiteLineLimit(linksModelToCalc,years,transport_techs)
    = (sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                     and transport_incidenceData_flip(linksData) = 1),
            transport_linesParamIn(linksData,years,transport_techs,"flowAlongLimit")
            * transport_linesParamIn(linksData,years,transport_techs,"linesUpperLimit"))
        + sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                        and transport_incidenceData_flip(linksData) = -1),
            transport_linesParamIn(linksData,years,transport_techs,"flowAgainstLimit")
            * transport_linesParamIn(linksData,years,transport_techs,"linesUpperLimit")))
    / sum(linksData$links_aggregate(linksModelToCalc,linksData),
            transport_linesParamIn(linksData,years,transport_techs,"linesUpperLimit"));

transport_linesParam(linksModelToCalc,years,transport_techs,"flowAlongLimit")
    $transport_infiniteLineLimit(linksModelToCalc,years,transport_techs)
    = (sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                     and transport_incidenceData_flip(linksData) = -1
                     and transport_linesParamIn(linksData,years,transport_techs,"linesUpperLimit") = inf),
            transport_linesParamIn(linksData,years,transport_techs,"flowAlongLimit"))
        + sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                        and transport_incidenceData_flip(linksData) = 1
                        and transport_linesParamIn(linksData,years,transport_techs,"linesUpperLimit") = inf),
            transport_linesParamIn(linksData,years,transport_techs,"flowAgainstLimit")))
    / sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                    and transport_linesParamIn(linksData,years,transport_techs,"linesUpperLimit") = inf ),
            1);

transport_linesParam(linksModelToCalc,years,transport_techs,"flowAgainstLimit")
    $transport_infiniteLineLimit(linksModelToCalc,years,transport_techs)
    = (sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                     and transport_incidenceData_flip(linksData) = 1
                     and transport_linesParamIn(linksData,years,transport_techs,"linesUpperLimit") = inf),
            transport_linesParamIn(linksData,years,transport_techs,"flowAlongLimit"))
        + sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                        and transport_incidenceData_flip(linksData) = -1
                        and transport_linesParamIn(linksData,years,transport_techs,"linesUpperLimit") = inf),
            transport_linesParamIn(linksData,years,transport_techs,"flowAgainstLimit")))
    / sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                    and transport_linesParamIn(linksData,years,transport_techs,"linesUpperLimit") = inf ),
            1);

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
        from remix.framework.tools.transport import build_cmat
    except ImportError:
        from sys import path
        model_dir = Path(r'%sourcedir% '.strip()).parents[3].as_posix()
        if model_dir not in path:
            path.append(model_dir)
        from remix.framework.tools.transport import build_cmat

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

* Initialise variables for linesBuild
transport_linesBuild.l(linksModel,years,transport_techs,vintage)
    $transport_availTech(linksModel,years,transport_techs,vintage)
    = transport_linesParam(linksModel,years,transport_techs,"linesBuild");
transport_linesBuild.lo(linksModel,yearsToCalc,transport_techs,vintage)
    $transport_availTech(linksModel,yearsToCalc,transport_techs,vintage)
    = transport_linesBuild.l(linksModel,yearsToCalc,transport_techs,vintage);
transport_linesBuild.fx(linksModel,years,transport_techs,vintage)
    $transport_linesParam(linksModel,years,transport_techs,"noExpansion")
    = transport_linesBuild.l(linksModel,years,transport_techs,vintage);

* Initialise variables for linesDecom
transport_linesDecom.l(linksModel,years,transport_techs,vintage)
    $(transport_decomTech(linksModel,years,transport_techs,vintage)
      and years.val < sum(yearsToCalc$(ord(yearsToCalc) = 1), yearsToCalc.val))
    = sum((years_a,years_aa)$(sameas(years-1, years_aa)
                      and years_a.val > years_aa.val - transport_techParam(transport_techs,vintage,'LifeTime')
                      and years_a.val <= years.val - transport_techParam(transport_techs,vintage,'LifeTime')
                      and transport_availTech(linksModel,years_a,transport_techs,vintage)),
        transport_linesBuild.l(linksModel,years_a,transport_techs,vintage));

transport_linesDecom.l(linksModel,yearsToCalc,transport_techs,vintage)
  $transport_decomTech(linksModel,yearsToCalc,transport_techs,vintage)
  = sum(years$
        (years.val < sum(yearsToCalc_a$(ord(yearsToCalc_a) = 1), yearsToCalc_a.val)
          and transport_availTech(linksModel,years,transport_techs,vintage)
          and years.val > sum(years_a$sameas(years_a, yearsToCalc-1), years_a.val) - transport_techParam(transport_techs,vintage,'LifeTime')
          and years.val <= yearsToCalc.val - transport_techParam(transport_techs,vintage,'LifeTime')),
      transport_linesBuild.l(linksModel,years,transport_techs,vintage))
    + sum(yearsToCalc_a$
        (yearsToCalc_a.val < sum(yearsToCalc_aa$(ord(yearsToCalc_aa) > 1), yearsToCalc_a.val)
          and transport_availTech(linksModel,yearsToCalc_a,transport_techs,vintage)
          and yearsToCalc_a.val > sum(years_a$sameas(years_a, yearsToCalc-1), years_a.val) - transport_techParam(transport_techs,vintage,'LifeTime')
          and yearsToCalc_a.val <= yearsToCalc.val - transport_techParam(transport_techs,vintage,'LifeTime')),
      transport_linesBuild.l(linksModel,yearsToCalc_a,transport_techs,vintage));
      ;

transport_linesDecom.lo(linksModel,yearsToCalc,transport_techs,vintage)
    $(transport_usedTech(linksModel,yearsToCalc,transport_techs,vintage)
        and not transport_techParam(transport_techs,vintage,"freeDecom"))
    = transport_linesDecom.l(linksModel,yearsToCalc,transport_techs,vintage)

* Calculate planned lines expansion
parameter transport_linesPlanned(linksModel,years,transport_techs,vintage);
transport_linesPlanned(linksModel,years,transport_techs,vintage) = 0;
loop(years,
  transport_linesPlanned(linksModel,years,transport_techs,vintage)
    =
    transport_linesPlanned(linksModel,years-1,transport_techs,vintage)
        $transport_usedTech(linksModel,years-1,transport_techs,vintage)
    + transport_linesBuild.l(linksModel,years,transport_techs,vintage)
        $transport_availTech(linksModel,years,transport_techs,vintage)
    - transport_linesDecom.l(linksModel,years,transport_techs,vintage)
        $transport_usedTech(linksModel,years,transport_techs,vintage);
);

* Set initial state for planned units
transport_linesTotal.l(linksModel,years,transport_techs,vintage)
  = transport_linesPlanned(linksModel,years,transport_techs,vintage)

* Calculate if planned lines expansion is bounded by upper and lower limits
set transport_lineBoundsFixed(linksModel,years,transport_techs);
transport_lineBoundsFixed(linksModel,years,transport_techs)
  $(sum(vintage$transport_usedTech(linksModel,years,transport_techs,vintage),
        transport_linesPlanned(linksModel,years,transport_techs,vintage))
    = transport_linesParam(linksModel,years,transport_techs,"linesUpperLimit")
  and sum(vintage$transport_usedTech(linksModel,years,transport_techs,vintage),
        transport_linesPlanned(linksModel,years,transport_techs,vintage))
    = transport_linesParam(linksModel,years,transport_techs,"linesLowerLimit"))
  = yes;

* Fix linesBuild, linesDecom, linesTotal if levels are predetermined by upper and lower limits
transport_linesBuild.fx(linksModel,years,transport_techs,vintage)
  $(transport_availTech(linksModel,years,transport_techs,vintage)
    and transport_lineBoundsFixed(linksModel,years,transport_techs))
  = transport_linesBuild.l(linksModel,years,transport_techs,vintage);
transport_linesDecom.fx(linksModel,years,transport_techs,vintage)
  $(transport_usedTech(linksModel,years,transport_techs,vintage)
    and transport_lineBoundsFixed(linksModel,years,transport_techs))
  = transport_linesDecom.l(linksModel,years,transport_techs,vintage);
transport_linesTotal.fx(linksModel,years,transport_techs,vintage)
  $(transport_usedTech(linksModel,years,transport_techs,vintage)
    and transport_lineBoundsFixed(linksModel,years,transport_techs))
  = transport_linesTotal.l(linksModel,years,transport_techs,vintage);

transport_linesTotal_MIP.up(linksModel,years,transport_techs,vintage)
    $(transport_usedTech(linksModel,years,transport_techs,vintage)
      and transport_techParam(transport_techs,vintage,"miplines") = 1)
    = transport_linesParam(linksModel,years,transport_techs,"linesUpperLimit");

* Add parameter for fixing capacities during myopic runs
parameter transport_linesDelta(linksModel,years,transport_techs);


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
Eq_transport_linesBalance(linksModelToCalc,yearsSel,transport_techs,vintage)
    $((transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
          or sum(years$sameas(years,yearsSel), transport_usedTech(linksModelToCalc,years-1,transport_techs,vintage)))
        and not transport_lineBoundsFixed(linksModelToCalc,yearsSel,transport_techs))
    ..
    transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
    =e=
    sum(yearsToCalc$(ord(yearsToCalc) = 1 and sameas(yearsToCalc, yearsSel)),
      sum(years$sameas(years, yearsToCalc),
        transport_linesTotal(linksModelToCalc,years-1,transport_techs,vintage)
          $transport_usedTech(linksModelToCalc,years-1,transport_techs,vintage)))
    + sum((yearsToCalc)$(ord(yearsToCalc) > 1 and sameas(yearsToCalc, yearsSel)),
      transport_linesTotal(linksModelToCalc,yearsToCalc-1,transport_techs,vintage)
        $transport_usedTech(linksModelToCalc,yearsToCalc-1,transport_techs,vintage))
    + transport_linesBuild(linksModelToCalc,yearsSel,transport_techs,vintage)
        $transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
    - transport_linesDecom(linksModelToCalc,yearsSel,transport_techs,vintage)
        $transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage);

* // ### Transport Lines Fixed Decommissioning
* // Balances fixed line decommissioning.
* // {Eq_transport_linesFixedDecom}
Eq_transport_linesFixedDecom(linksModelToCalc,yearsSel,transport_techs,vintage)
    $(transport_decomTech(linksModelToCalc,yearsSel,transport_techs,vintage)
        and not transport_techParam(transport_techs,vintage,"freeDecom") = 1
        and not transport_lineBoundsFixed(linksModelToCalc,yearsSel,transport_techs))
    ..
    transport_linesDecom(linksModelToCalc,yearsSel,transport_techs,vintage)
    =e=
    sum(years$
        (transport_availTech(linksModelToCalc,years,transport_techs,vintage)
            and years.val > sum(yearsToCalc$sameas(yearsToCalc+1, yearsSel), yearsToCalc.val) - transport_techParam(transport_techs,vintage,'LifeTime')
            and years.val <= yearsSel.val - transport_techParam(transport_techs,vintage,'LifeTime')),
        transport_linesBuild(linksModelToCalc,years,transport_techs,vintage));

* // ### Transport Lines Free Decommissioning
* // Balances free line decommissioning.
* // {Eq_transport_linesFreeDecom}
Eq_transport_linesFreeDecom(linksModelToCalc,yearsSel,transport_techs,vintage)
    $((transport_decomTech(linksModelToCalc,yearsSel,transport_techs,vintage)
        or transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage))
        and transport_techParam(transport_techs,vintage,"freeDecom") = 1)
    ..
    sum(years$
          ((transport_decomTech(linksModelToCalc,years,transport_techs,vintage)
            or transport_usedTech(linksModelToCalc,years,transport_techs,vintage))
            and years.val < sum(yearsToCalc_a$(ord(yearsToCalc_a)=1), yearsToCalc_a.val)),
        transport_linesDecom(linksModelToCalc,years,transport_techs,vintage))
    + sum(yearsToCalc$
          ((transport_decomTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
            or transport_usedTech(linksModelToCalc,yearsToCalc,transport_techs,vintage))
            and yearsToCalc.val >= sum(yearsToCalc_a$(ord(yearsToCalc_a)=1), yearsToCalc_a.val)
            and yearsToCalc.val <= yearsSel.val),
        transport_linesDecom(linksModelToCalc,yearsToCalc,transport_techs,vintage))
    =g=
    sum(years$
          (transport_availTech(linksModelToCalc,years,transport_techs,vintage)
            and years.val < sum(yearsToCalc$(ord(yearsToCalc)=1), yearsToCalc.val) - transport_techParam(transport_techs,vintage,'LifeTime')),
        transport_linesBuild(linksModelToCalc,years,transport_techs,vintage))
    + sum(yearsToCalc$
          (transport_availTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
            and yearsToCalc.val >= sum(yearsToCalc_a$(ord(yearsToCalc_a)=1), yearsToCalc_a.val)
            and yearsToCalc.val <= yearsSel.val - transport_techParam(transport_techs,vintage,'LifeTime')),
        transport_linesBuild(linksModelToCalc,yearsToCalc,transport_techs,vintage));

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
    transport_flowProfile(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage,"along")
    * transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
    * transport_techParam(transport_techs,vintage,"flowUpperLimit")
    ;

* // ### Transport Lines Flow Against Upper Limit
* // Ensures lines flow against upper limit.
* // {Eq_transport_flowAgainstUpperLimit}
Eq_transport_flowAgainstUpperLimit(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
    $transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
    ..
    transport_flowAgainst(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
    =l=
    transport_flowProfile(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage,"against")
    * transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
    * transport_techParam(transport_techs,vintage,"flowUpperLimit")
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

Model M_transport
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
