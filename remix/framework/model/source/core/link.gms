* SPDX-FileCopyrightText: Copyright (c) 2023 German Aerospace Center (DLR)
* SPDX-License-Identifier: BSD-3-Clause

* // # core_link
* // The equations in this file describe the commodity link in the model.

* // ## Variables
* // {special_table_link_variables}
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
  link_linesTotal_MIP(linksModel,years,link_techs,vintage
    ) "Total integer number of active links in the system"

positive variables
  link_linesBuild(linksModel,years,link_techs,vintage
    ) "Number of links built"
  link_linesDecom(linksModel,years,link_techs,vintage
    ) "Number of links decommissioned"
  link_linesTotal(linksModel,years,link_techs,vintage
    ) "Total number of active links in the system"

  link_flowAlong(timeModel,linksModel,years,link_techs,vintage
    ) "Flow along the line for each time step"
  link_flowAgainst(timeModel,linksModel,years,link_techs,vintage
    ) "Flow against the line for each time step (for bidirectional lines)"

variables
  link_dcopf_voltageAngle(timeModel,nodesModel,years,gridSegments
    ) "Net import / export to the grid segment modelled as DC optimal power flow"
;

* The table headers in the parameter input sets represent the following:
* "Title | Description| Constraints | Type |  Units | Ontology"

* // ## Input Files
** // INPUT: link_linesParam | IAO:0000100:data set
* // ### link_linesParam
* // Title: Transport Lines Parameters
* // Description: Transport line parameters describe the lines building and decommissioning of links.
* // {table_link_linesParam}
set pc_link_linesParam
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
table link_linesParamIn(linksData,years,link_techs,pc_link_linesParam)
$onDelim
$if exist %gams.scrDir%/link_linesparam.csv $include %gams.scrDir%/link_linesparam.csv
$offDelim
$if not exist %gams.scrDir%/link_linesparam.csv $log "No bounds for links included"
;

** // INPUT: link_flowProfile | IAO:0000100:data set
* // ### link_flowProfile
* // Title: Line Specific Flow Profiles
* // Description: Profile for link upper line flows along and against an edge.
* // {table_link_flowProfile}
set pc_link_flowProfile
    /
    along               "Flow along | Profile for the upper limit of a flow along a link relative to its capacity |"
    against             "Flow against | Profile for the upper limit of a flow against a link relative to its capacity |"
    /;

table link_flowProfileLoad(linksData,years,link_techs,pc_link_flowProfile,timeModel)
$onDelim
$if exist %gams.scrDir%/link_flowprofile.csv $include %gams.scrDir%/link_flowprofile.csv
$offDelim
$if not exist %gams.scrDir%/link_flowprofile.csv $log "No profile for link line flow limits included."
;
parameter link_flowProfileIn(timeModel,linksData,years,link_techs,pc_link_flowProfile);
option link_flowProfileIn < link_flowProfileLoad;
option clear = link_flowProfileLoad;

** // INPUT: link_techParam | IAO:0000100:data set
* // ### link_techParam
* // Title: Transport Technology Parameters
* // Description: Transport tech parameters describe the operational properties of the links.
* // {table_link_techParam}
set pc_link_techParam
    /
    lifeTime            "Technical lifetime | Technical life time of the unit for calculating decommissioning | minimum:0 | integer | {span} | OEO_00000339:operational life time"
    freeDecom           "Free decommissioning | Allow decommissioning of the unit before the end of the technical life time | | boolean | {none} | OEO_00000339:program parameter"
    mipLines            "MIP lines | Model the lines of the technology as integer values | | boolean | {none} | OEO_00000339:program parameter"
    flowUpperLimit      "Flow upper limit | Upper limit for the flow factor per line | minimum:0;default:'inf' | number | {none} | OEO_00000104:constraint"
    /;
table link_techParam(link_techs,vintage,pc_link_techParam)
$onDelim
$if exist %gams.scrDir%/link_techparam.csv $include %gams.scrDir%/link_techparam.csv
$offDelim
$if not exist %gams.scrDir%/link_techparam.csv $log "No technology parameters for links included"
;

** // INPUT: link_coefficient | IAO:0000100:data set
* // ### link_coefficient
* // Title: Transport Coefficients
* // Description: Transport coefficients describe the flow properties of the links.
* // {table_link_coefficient}
set pc_link_coefficient
    /
    coefficient         "Coefficient | Coefficient for maximum commodity flow per line | minimum:0 | number | {rate} | MISSING_TERM:transmission coefficient"
    /;
table link_coefficient(link_techs,vintage,commodity,pc_link_coefficient)
$ondelim
$if exist %gams.scrDir%/link_coefficient.csv $include %gams.scrDir%/link_coefficient.csv
$if not exist %gams.scrDir%/link_coefficient.csv $if exist %gams.scrDir%/link_sizeparam.csv $include %gams.scrDir%/link_sizeparam.csv
$if not exist %gams.scrDir%/link_coefficient.csv $if exist %gams.scrDir%/link_sizeparam.csv $log "Project is still using the old file name link_sizeParam.dat, please change it to link_coefficient.dat in the future."
$offdelim
$if not exist %gams.scrDir%/link_coefficient.csv $log "No coefficients for maximum commodity flow included"
;

** // INPUT: link_coefPerFlow | IAO:0000100:data set
* // ### link_coefPerFlow
* // Title: Transport Coefficients per Flow
* // Description: Transport coefficients per flow describe the effect of flow events on links.
* // {table_link_coefPerFlow}
set pc_link_coefPerFlow
    /
    coefPerFlow         "Coefficient per flow | Coefficients for losses and gains per flow | | number | {rate} | MISSING_TERM:transmission coefficient"
    /;
table link_coefPerFlow(link_techs,vintage,commodity,pc_link_coefPerFlow)
$ondelim
$if exist %gams.scrDir%/link_coefperflow.csv $include %gams.scrDir%/link_coefperflow.csv
$offdelim
$if not exist %gams.scrDir%/link_coefperflow.csv $log "No coefficients for losses and gains per flow included"
;

** // INPUT: link_coefPerDistance | IAO:0000100:data set
* // ### link_coefPerDistance
* // Title: Transport Coefficients per Distance
* // Description: Transport coefficients per distance describe the effect of flow events on links as function of the distance.
* // {table_link_coefPerDistance}
set pc_link_coefPerDistance
    /
    coefPerDistance     "Coefficient per distance | Coefficients for losses and gains per flow times distance | | number | {rate} | OEO_00030019:process attribute"
    /;
table link_coefPerDistance(link_techs,vintage,commodity,link_types,pc_link_coefPerDistance)
$ondelim
$if exist %gams.scrDir%/link_coefperdistance.csv $include %gams.scrDir%/link_coefperdistance.csv
$offdelim
$if not exist %gams.scrDir%/link_coefperdistance.csv $log "No coefficients for losses and gains per flow times distance included"
;

** // INPUT: link_reactPerDistance | IAO:0000100:data set
* // ### link_reactPerDistance
* // Title: Transport Reactacnce per Distance
* // Description: Transport reactance per distance can be given for electrical power lines.
* // {table_link_reactPerDistance}
set pc_link_reactPerDistance
    /
    reactPerDistance    "Reactance per distance | Electrical reactance per distance | | number | {rate} | OEO_00030019:process attribute"
    /;
table link_reactPerDistance(link_techs,vintage,link_types,pc_link_reactPerDistance)
$ondelim
$if exist %gams.scrDir%/link_reactperdistance.csv $include %gams.scrDir%/link_reactperdistance.csv
$offdelim
$if not exist %gams.scrDir%/link_reactperdistance.csv $log "No electrical reactance per distance included"
;

** // INPUT: link_lengthParam | IAO:0000100:data set
* // ### link_lengthParam
* // Title: Link Length Parameters
* // Description: Link length parameters define the length of transmission lines.
* // {table_link_lengthParam}
set pc_link_lengthParam
    /
    length            "Length | Physical distance between two regions | minimum:0 | number | {length} | BFO_0000026:one-dimensional spatial region"
    /;
table link_lengthParamIn(linksData,link_types,pc_link_lengthParam)
$onDelim
$if exist %gams.scrDir%/link_lengthparam.csv $include %gams.scrDir%/link_lengthparam.csv
$offDelim
$if not exist %gams.scrDir%/link_lengthparam.csv $log "No lengths for links included"
;

** // INPUT: link_gridSegments | IAO:0000100:data set
* // ### link_gridSegments
* // Title: Transport Grid Segments
* // Description: Used to specify calculation method for certain grid segments.
* // {table_link_gridSegments}
set pc_link_gridSegments
    /
    useDCopf            "Use DC optimal power flow | Use DC optimal power flow for the grid segment with all contained link and link-technology combinations | | boolean | {none}| OEO_00000339:program parameter"
    /;
table link_gridSegmentsLoad(gridSegments,linksData,link_techs,pc_link_gridSegments)
$onDelim
$if exist %gams.scrDir%/link_gridsegments.csv $include %gams.scrDir%/link_gridsegments.csv
$offDelim
$if not exist %gams.scrDir%/link_gridsegments.csv $log "No grid segments for links included"
;
parameter link_gridSegmentsIn(linksData,link_techs,gridSegments,pc_link_gridSegments);
option link_gridSegmentsIn < link_gridSegmentsLoad;

$offEmpty
$onListing

link_coefPerDistance(link_techs,vintage,commodity,link_types,"coefPerDistance")
    $(link_coefPerDistance(link_techs,vintage,commodity,link_types,"coefPerDistance") = 0)
    = link_coefficient(link_techs,vintage,commodity,"coefficient");

parameter link_linesParam(linksModel,years,link_techs,pc_link_linesParam);
link_linesParam(linksModelToCalc,years,link_techs,pc_link_linesParam)
    = sum(linksData$links_aggregate(linksModelToCalc,linksData), link_linesParamIn(linksData,years,link_techs,pc_link_linesParam));

* === modify link_flowProfileIn vector to fill with default values, in case profile is not specified ===
link_linesParamIn(linksData,years,link_techs,"flowAlongLimit")
    $(not link_linesParamIn(linksData,years,link_techs,"limitFlows"))
    = 1;

link_linesParamIn(linksData,years,link_techs,"flowAgainstLimit")
    $(not link_linesParamIn(linksData,years,link_techs,"limitFlows"))
    = 1;

set link_hasflowProfileIn(linksData,years,link_techs,pc_link_flowProfile);
option link_hasflowProfileIn < link_flowProfileIn;

link_flowProfileIn(timeModel,linksData,years,link_techs,"along")
    $(not link_hasflowProfileIn(linksData,years,link_techs,"along"))
    = link_linesParamIn(linksData,years,link_techs,"flowAlongLimit");

link_flowProfileIn(timeModel,linksData,years,link_techs,"against")
    $(not link_hasflowProfileIn(linksData,years,link_techs,"against"))
    = link_linesParamIn(linksData,years,link_techs,"flowAgainstLimit");

* // ## Load lines from gdx file
$iftheni.cfgdx not %capsfromgdx%==None
link_linesParam(linksModel,years,link_techs,"linesBuild")
  = sum(vintage,
        link_lines(%selscen%linksModel,years,link_techs,vintage,"build"));
link_linesParam(linksModel,years,link_techs,"linesUpperLimit")
  = sum(vintage,
        link_lines(%selscen%linksModel,years,link_techs,vintage,"total"));
link_linesParam(linksModel,years,link_techs,"linesLowerLimit")
  = link_linesParam(linksModel,years,link_techs,"linesUpperLimit");
link_linesParam(linksModel,years,link_techs,"noExpansion")
  = yes;
$endif.cfgdx

* === parameters for profile aggregation ===

set link_finiteLineLimit(linksModel,years,link_techs);
link_finiteLineLimit(linksModelToCalc,yearsToCalc,link_techs)
    = sum(linksData$links_aggregate(linksModelToCalc,linksData), link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit")) > 0
        and sum(linksData$links_aggregate(linksModelToCalc,linksData), link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit")) < inf;

set link_infiniteLineLimit(linksModel,years,link_techs);
link_infiniteLineLimit(linksModelToCalc,yearsToCalc,link_techs)
    = sum(linksData$links_aggregate(linksModelToCalc,linksData), link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit")) = inf;
$offEmpty

parameter link_lengthParam(linksModel,link_types,pc_link_lengthParam);
link_lengthParam(linksModelToCalc,link_types,pc_link_lengthParam)
    = sum(linksData$links_aggregate(linksModelToCalc,linksData), link_lengthParamIn(linksData,link_types,pc_link_lengthParam))
        / sum(linksData$links_aggregate(linksModelToCalc,linksData), 1);

parameter link_gridSegments(linksModel,link_techs,gridSegments,pc_link_gridSegments);
link_gridSegments(linksModelToCalc,link_techs,gridSegments,pc_link_gridSegments)
    = smax(linksData$links_aggregate(linksModelToCalc,linksData), link_gridSegmentsIn(linksData,link_techs,gridSegments,pc_link_gridSegments));

parameter link_dcopf_Xtech(linksModel,years,link_techs,vintage,gridSegments);
link_dcopf_Xtech(linksModelToCalc,yearsToCalc,link_techs,vintage,gridSegments)
    $(link_gridSegments(linksModelToCalc,link_techs,gridSegments,"useDCopf")
        and link_linesParam(linksModelToCalc,yearsToCalc,link_techs,"circuits") > 0
        and sum(link_types, link_reactPerDistance(link_techs,vintage,link_types,"reactPerDistance")) > 0 )
    = (1 / sum(linksData
                $links_aggregate(linksModelToCalc,linksData),
            1 / ( sum(link_types,
                        link_lengthParamIn(linksData,link_types,"length")
                        * link_reactPerDistance(link_techs,vintage,link_types,"reactPerDistance"))
                    / link_linesParam(linksModelToCalc,yearsToCalc,link_techs,"circuits"))));

set link_hasflowProfile(linksModel,years,link_techs,pc_link_flowProfile);
link_hasflowProfile(linksModelToCalc,yearsToCalc,link_techs,pc_link_flowProfile)
    = sum(linksData$links_aggregate(linksModelToCalc,linksData),
            link_hasflowProfileIn(linksData,yearsToCalc,link_techs,pc_link_flowProfile));

* ==== parameter modifications ====
link_linesParam(linksModelToCalc,yearsToCalc,link_techs,"linesLowerLimit")
    $sum(vintage, link_techParam(link_techs,vintage,"mipLines"))
    = floor(link_linesParam(linksModelToCalc,yearsToCalc,link_techs,"linesLowerLimit"));
link_linesParam(linksModelToCalc,yearsToCalc,link_techs,"linesUpperLimit")
    $sum(vintage, link_techParam(link_techs,vintage,"mipLines"))
    = ceil(link_linesParam(linksModelToCalc,yearsToCalc,link_techs,"linesUpperLimit"));


* ==== calculation of mappings ====

* Technologies with a lifeTime > 0 are available
set link_availTech(linksModel,years,link_techs,vintage);
link_availTech(linksModel,years,link_techs,vintage)
    $(vintage.val = smax(vintage_a$(vintage_a.val <= years.val
        and link_techParam(link_techs,vintage_a,"lifeTime") > 0), vintage_a.val)) = yes;

* Technologies to optimize become unavailable if they have an linesUpperLimit of 0
link_availTech(linksModelToCalc,years,link_techs,vintage)
    $(yearsToCalc(years) and link_linesParam(linksModelToCalc,years,link_techs,"linesUpperLimit") = 0 ) = no;

* Technologies already built become unavailable if they have an linesBuild of 0
link_availTech(linksModelToCalc,years,link_techs,vintage)
    $( ( not yearsToCalc(years)) and link_linesParam(linksModelToCalc,years,link_techs,"linesBuild") = 0 ) = no;

* Used technologies are available technologies over their technical lifeTime
set link_usedTech(linksModel,years,link_techs,vintage);
link_usedTech(linksModelToCalc,years,link_techs,vintage)
    $(vintage.val <= years.val
        and years.val < smax(years_a$link_availTech(linksModelToCalc,years_a,link_techs,vintage),
                                years_a.val + link_techParam(link_techs,vintage,"lifeTime"))
        ) = yes;

* Technologies have to be decomissioned in the interval of first avail + lifetime to last avail + lifetime
set link_decomTech(linksModel,years,link_techs,vintage);
link_decomTech(linksModel,years,link_techs,vintage)
  $(sum(years_a$link_usedTech(linksModel,years_a,link_techs,vintage), 1)
    and sum(yearsToCalc
      $(sameas(years, yearsToCalc)
        and yearsToCalc.val >= smin(years_a$link_availTech(linksModel,years_a,link_techs,vintage), years_a.val) + link_techParam(link_techs,vintage,"lifeTime")
        and yearsToCalc.val <= smax(years_a$link_availTech(linksModel,years_a,link_techs,vintage), years_a.val) + link_techParam(link_techs,vintage,"lifeTime")), 1))
  = yes;

* Extend the decom frame to the year after the last year of usedTech
link_decomTech(linksModel,yearsToCalc,link_techs,vintage)
  $(link_usedTech(linksModel,yearsToCalc-1,link_techs,vintage)
    and link_decomTech(linksModel,yearsToCalc-1,link_techs,vintage))
  = yes;

parameter link_flowProfile(timeModel,linksModel,years,link_techs,vintage,pc_link_flowProfile);

link_flowProfile(timeModelToCalc,linksModelToCalc,yearsToCalc,link_techs,vintage,"along")
    $link_finiteLineLimit(linksModelToCalc,yearsToCalc,link_techs)
    = (sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                     and link_incidenceData_flip(linksData) = -1),
            link_flowProfileIn(timeModelToCalc,linksData,yearsToCalc,link_techs,"along")
            * link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit"))
        + sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                        and link_incidenceData_flip(linksData) = 1),
            link_flowProfileIn(timeModelToCalc,linksData,yearsToCalc,link_techs,"against")
            * link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit")))
    / sum(linksData$links_aggregate(linksModelToCalc,linksData),
            link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit"));

link_flowProfile(timeModelToCalc,linksModelToCalc,yearsToCalc,link_techs,vintage,"against")
    $link_finiteLineLimit(linksModelToCalc,yearsToCalc,link_techs)
    = (sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                     and link_incidenceData_flip(linksData) = -1),
            link_flowProfileIn(timeModelToCalc,linksData,yearsToCalc,link_techs,"against")
            * link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit"))
        + sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                        and link_incidenceData_flip(linksData) = 1),
            link_flowProfileIn(timeModelToCalc,linksData,yearsToCalc,link_techs,"along")
            * link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit")))
    / sum(linksData$links_aggregate(linksModelToCalc,linksData),
            link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit"));

link_flowProfile(timeModelToCalc,linksModelToCalc,yearsToCalc,link_techs,vintage,"along")
    $link_infiniteLineLimit(linksModelToCalc,yearsToCalc,link_techs)
    = (sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                     and link_incidenceData_flip(linksData) = -1
                     and link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit") = inf ),
            link_flowProfileIn(timeModelToCalc,linksData,yearsToCalc,link_techs,"along"))
        + sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                        and link_incidenceData_flip(linksData) = 1
                        and link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit") = inf ),
            link_flowProfileIn(timeModelToCalc,linksData,yearsToCalc,link_techs,"against")))
    / sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                    and link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit") = inf ),
            1);

link_flowProfile(timeModelToCalc,linksModelToCalc,yearsToCalc,link_techs,vintage,"against")
    $link_infiniteLineLimit(linksModelToCalc,yearsToCalc,link_techs)
    = (sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                     and link_incidenceData_flip(linksData) = -1
                     and link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit") = inf ),
            link_flowProfileIn(timeModelToCalc,linksData,yearsToCalc,link_techs,"against"))
        + sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                        and link_incidenceData_flip(linksData) = 1
                        and link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit") = inf ),
            link_flowProfileIn(timeModelToCalc,linksData,yearsToCalc,link_techs,"along")))
    / sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                    and link_linesParamIn(linksData,yearsToCalc,link_techs,"linesUpperLimit") = inf ),
            1);
option clear = link_flowProfileIn;

* Orientation of links affects the flowAlongLimit/flowAgainstLimit

link_linesParam(linksModelToCalc,years,link_techs,"flowAlongLimit")
    $link_finiteLineLimit(linksModelToCalc,years,link_techs)
    = (sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                     and link_incidenceData_flip(linksData) = -1),
            link_linesParamIn(linksData,years,link_techs,"flowAlongLimit")
            * link_linesParamIn(linksData,years,link_techs,"linesUpperLimit"))
        + sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                        and link_incidenceData_flip(linksData) = 1),
            link_linesParamIn(linksData,years,link_techs,"flowAgainstLimit")
            * link_linesParamIn(linksData,years,link_techs,"linesUpperLimit")))
    / sum(linksData$links_aggregate(linksModelToCalc,linksData),
            link_linesParamIn(linksData,years,link_techs,"linesUpperLimit"));

link_linesParam(linksModelToCalc,years,link_techs,"flowAgainstLimit")
    $link_finiteLineLimit(linksModelToCalc,years,link_techs)
    = (sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                     and link_incidenceData_flip(linksData) = 1),
            link_linesParamIn(linksData,years,link_techs,"flowAlongLimit")
            * link_linesParamIn(linksData,years,link_techs,"linesUpperLimit"))
        + sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                        and link_incidenceData_flip(linksData) = -1),
            link_linesParamIn(linksData,years,link_techs,"flowAgainstLimit")
            * link_linesParamIn(linksData,years,link_techs,"linesUpperLimit")))
    / sum(linksData$links_aggregate(linksModelToCalc,linksData),
            link_linesParamIn(linksData,years,link_techs,"linesUpperLimit"));

link_linesParam(linksModelToCalc,years,link_techs,"flowAlongLimit")
    $link_infiniteLineLimit(linksModelToCalc,years,link_techs)
    = (sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                     and link_incidenceData_flip(linksData) = -1
                     and link_linesParamIn(linksData,years,link_techs,"linesUpperLimit") = inf),
            link_linesParamIn(linksData,years,link_techs,"flowAlongLimit"))
        + sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                        and link_incidenceData_flip(linksData) = 1
                        and link_linesParamIn(linksData,years,link_techs,"linesUpperLimit") = inf),
            link_linesParamIn(linksData,years,link_techs,"flowAgainstLimit")))
    / sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                    and link_linesParamIn(linksData,years,link_techs,"linesUpperLimit") = inf ),
            1);

link_linesParam(linksModelToCalc,years,link_techs,"flowAgainstLimit")
    $link_infiniteLineLimit(linksModelToCalc,years,link_techs)
    = (sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                     and link_incidenceData_flip(linksData) = 1
                     and link_linesParamIn(linksData,years,link_techs,"linesUpperLimit") = inf),
            link_linesParamIn(linksData,years,link_techs,"flowAlongLimit"))
        + sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                        and link_incidenceData_flip(linksData) = -1
                        and link_linesParamIn(linksData,years,link_techs,"linesUpperLimit") = inf),
            link_linesParamIn(linksData,years,link_techs,"flowAgainstLimit")))
    / sum(linksData$(links_aggregate(linksModelToCalc,linksData)
                    and link_linesParamIn(linksData,years,link_techs,"linesUpperLimit") = inf ),
            1);

* Mapping for grid segments using DC optimal power flow
set gridSegments_dcopf(linksModel,link_techs,gridSegments);
gridSegments_dcopf(linksModelToCalc,link_techs,gridSegments)
    $link_gridSegments(linksModelToCalc,link_techs,gridSegments,"useDCopf")
$iftheni.opfmethod %opfmethod%==disable
    = no;
$else.opfmethod
    = yes;
$endif.opfmethod

* Ensure each grid segment uses exactly one commodity
parameter checkGridSegmentCommodities(gridSegments);
checkGridSegmentCommodities(gridSegments)
    = sum (commodity$(sum((linksModelToCalc,link_techs,vintage)
                            $( link_coefficient(link_techs,vintage,commodity,"coefficient") > 0
                                and gridSegments_dcopf(linksModelToCalc,link_techs,gridSegments)) , 1) > 0), 1);

parameter link_incidenceSegments(nodesModel,linksModel,years,gridSegments);
link_incidenceSegments(nodesModelToCalc,linksModelToCalc,yearsToCalc,gridSegments)
    $(sum((link_techs,vintage)$(link_usedTech(linksModelToCalc,yearsToCalc,link_techs,vintage)
                                        and gridSegments_dcopf(linksModelToCalc,link_techs,gridSegments)
                                        and link_incidenceModel(nodesModelToCalc,linksModelToCalc) <> 0), 1) > 0)
    = link_incidenceModel(nodesModelToCalc,linksModelToCalc);


$onVerbatim
$iftheni.opfmethod %opfmethod%==kirchhoff
$offVerbatim

* Generate cycles based on the network for the Kirchhoff approach
parameter link_Cmat(cycles,linksModel,years,gridSegments);
embeddedCode Python:

    try:
        from remix.framework.tools.link import build_cmat
    except ImportError:
        from sys import path
        model_dir = Path(r'%sourcedir% '.strip()).parents[3].as_posix()
        if model_dir not in path:
            path.append(model_dir)
        from remix.framework.tools.link import build_cmat

    inc = gams.get("link_incidenceSegments")
    C_mat = build_cmat(inc)
    gams.set("link_Cmat", C_mat)
endEmbeddedCode link_Cmat

$onVerbatim
$endif.opfmethod
$offVerbatim

scalar link_enableMIP;
link_enableMIP = sum(link_usedTech(linksModelToCalc,yearsToCalc,link_techs,vintage)$link_techParam(link_techs,vintage,"mipLines"), 1 );


* ==== definition of variables ====

* Initialise variables for linesBuild
link_linesBuild.l(linksModel,years,link_techs,vintage)
    $link_availTech(linksModel,years,link_techs,vintage)
    = link_linesParam(linksModel,years,link_techs,"linesBuild");
link_linesBuild.lo(linksModel,yearsToCalc,link_techs,vintage)
    $link_availTech(linksModel,yearsToCalc,link_techs,vintage)
    = link_linesBuild.l(linksModel,yearsToCalc,link_techs,vintage);
link_linesBuild.fx(linksModel,years,link_techs,vintage)
    $link_linesParam(linksModel,years,link_techs,"noExpansion")
    = link_linesBuild.l(linksModel,years,link_techs,vintage);

* Initialise variables for linesDecom
link_linesDecom.l(linksModel,years,link_techs,vintage)
    $(link_decomTech(linksModel,years,link_techs,vintage)
      and years.val < sum(yearsToCalc$(ord(yearsToCalc) = 1), yearsToCalc.val))
    = sum((years_a,years_aa)$(sameas(years-1, years_aa)
                      and years_a.val > years_aa.val - link_techParam(link_techs,vintage,'LifeTime')
                      and years_a.val <= years.val - link_techParam(link_techs,vintage,'LifeTime')
                      and link_availTech(linksModel,years_a,link_techs,vintage)),
        link_linesBuild.l(linksModel,years_a,link_techs,vintage));

link_linesDecom.l(linksModel,yearsToCalc,link_techs,vintage)
  $link_decomTech(linksModel,yearsToCalc,link_techs,vintage)
  = sum(years$
        (years.val < sum(yearsToCalc_a$(ord(yearsToCalc_a) = 1), yearsToCalc_a.val)
          and link_availTech(linksModel,years,link_techs,vintage)
          and years.val > sum(years_a$sameas(years_a, yearsToCalc-1), years_a.val) - link_techParam(link_techs,vintage,'LifeTime')
          and years.val <= yearsToCalc.val - link_techParam(link_techs,vintage,'LifeTime')),
      link_linesBuild.l(linksModel,years,link_techs,vintage))
    + sum(yearsToCalc_a$
        (yearsToCalc_a.val < sum(yearsToCalc_aa$(ord(yearsToCalc_aa) > 1), yearsToCalc_a.val)
          and link_availTech(linksModel,yearsToCalc_a,link_techs,vintage)
          and yearsToCalc_a.val > sum(years_a$sameas(years_a, yearsToCalc-1), years_a.val) - link_techParam(link_techs,vintage,'LifeTime')
          and yearsToCalc_a.val <= yearsToCalc.val - link_techParam(link_techs,vintage,'LifeTime')),
      link_linesBuild.l(linksModel,yearsToCalc_a,link_techs,vintage));
      ;

link_linesDecom.lo(linksModel,yearsToCalc,link_techs,vintage)
    $(link_usedTech(linksModel,yearsToCalc,link_techs,vintage)
        and not link_techParam(link_techs,vintage,"freeDecom"))
    = link_linesDecom.l(linksModel,yearsToCalc,link_techs,vintage)

* Calculate planned lines expansion
parameter link_linesPlanned(linksModel,years,link_techs,vintage);
link_linesPlanned(linksModel,years,link_techs,vintage) = 0;
loop(years,
  link_linesPlanned(linksModel,years,link_techs,vintage)
    =
    link_linesPlanned(linksModel,years-1,link_techs,vintage)
        $link_usedTech(linksModel,years-1,link_techs,vintage)
    + link_linesBuild.l(linksModel,years,link_techs,vintage)
        $link_availTech(linksModel,years,link_techs,vintage)
    - link_linesDecom.l(linksModel,years,link_techs,vintage)
        $link_usedTech(linksModel,years,link_techs,vintage);
);

* Set initial state for planned units
link_linesTotal.l(linksModel,years,link_techs,vintage)
  = link_linesPlanned(linksModel,years,link_techs,vintage)

* Calculate if planned lines expansion is bounded by upper and lower limits
set link_lineBoundsFixed(linksModel,years,link_techs);
link_lineBoundsFixed(linksModel,years,link_techs)
  $(sum(vintage$link_usedTech(linksModel,years,link_techs,vintage),
        link_linesPlanned(linksModel,years,link_techs,vintage))
    = link_linesParam(linksModel,years,link_techs,"linesUpperLimit")
  and sum(vintage$link_usedTech(linksModel,years,link_techs,vintage),
        link_linesPlanned(linksModel,years,link_techs,vintage))
    = link_linesParam(linksModel,years,link_techs,"linesLowerLimit"))
  = yes;

* Fix linesBuild, linesDecom, linesTotal if levels are predetermined by upper and lower limits
link_linesBuild.fx(linksModel,years,link_techs,vintage)
  $(link_availTech(linksModel,years,link_techs,vintage)
    and link_lineBoundsFixed(linksModel,years,link_techs))
  = link_linesBuild.l(linksModel,years,link_techs,vintage);
link_linesDecom.fx(linksModel,years,link_techs,vintage)
  $(link_usedTech(linksModel,years,link_techs,vintage)
    and link_lineBoundsFixed(linksModel,years,link_techs))
  = link_linesDecom.l(linksModel,years,link_techs,vintage);
link_linesTotal.fx(linksModel,years,link_techs,vintage)
  $(link_usedTech(linksModel,years,link_techs,vintage)
    and link_lineBoundsFixed(linksModel,years,link_techs))
  = link_linesTotal.l(linksModel,years,link_techs,vintage);

link_linesTotal_MIP.up(linksModel,years,link_techs,vintage)
    $(link_usedTech(linksModel,years,link_techs,vintage)
      and link_techParam(link_techs,vintage,"miplines") = 1)
    = link_linesParam(linksModel,years,link_techs,"linesUpperLimit");

* Add parameter for fixing capacities during myopic runs
parameter link_linesDelta(linksModel,years,link_techs);


* ==== declaration of equations ====

equations
  Eq_link_linesBalance(linksModel,years,link_techs,vintage
    ) "Ensures the lines balance over the planning period."
  Eq_link_linesFixedDecom(linksModel,years,link_techs,vintage
    ) "Restricts the fixed decommissioning of lines over the planning period."
  Eq_link_linesFreeDecom(linksModel,years,link_techs,vintage
    ) "Restricts the free decommissioning of lines over the planning period."
  Eq_link_linesUpperLimit(linksModel,years,link_techs
    ) "Upper bound for the total number of lines."
  Eq_link_linesLowerLimit(linksModel,years,link_techs
    ) "Lower bound for the total number of lines."
  Eq_link_linesTotalMIP(linksModel,years,link_techs,vintage
    ) "Fixes the total number of lines to the corresponding integer variable."

  Eq_link_flowAlongUpperLimit(timeModel,linksModel,years,link_techs,vintage
    ) "Upper bound for the flow along the lines."
  Eq_link_flowAgainstUpperLimit(timeModel,linksModel,years,link_techs,vintage
    ) "Upper bound for the total flow."
  Eq_link_dcopf_angleFlows(timeModel,linksModel,years,gridSegments
    )
  Eq_link_dcopf_cycleFlows(timeModel,years,cycles,gridSegments
    )
  ;


* ==== equation definition ====
* // ## Equations
* // ### Transport Lines Balance
* // Ensures that the link between nodes is balanced.
* // {Eq_link_linesBalance}
Eq_link_linesBalance(linksModelToCalc,yearsSel,link_techs,vintage)
    $((link_usedTech(linksModelToCalc,yearsSel,link_techs,vintage)
          or sum(years$sameas(years,yearsSel), link_usedTech(linksModelToCalc,years-1,link_techs,vintage)))
        and not link_lineBoundsFixed(linksModelToCalc,yearsSel,link_techs))
    ..
    link_linesTotal(linksModelToCalc,yearsSel,link_techs,vintage)
    =e=
    sum(yearsToCalc$(ord(yearsToCalc) = 1 and sameas(yearsToCalc, yearsSel)),
      sum(years$sameas(years, yearsToCalc),
        link_linesTotal(linksModelToCalc,years-1,link_techs,vintage)
          $link_usedTech(linksModelToCalc,years-1,link_techs,vintage)))
    + sum((yearsToCalc)$(ord(yearsToCalc) > 1 and sameas(yearsToCalc, yearsSel)),
      link_linesTotal(linksModelToCalc,yearsToCalc-1,link_techs,vintage)
        $link_usedTech(linksModelToCalc,yearsToCalc-1,link_techs,vintage))
    + link_linesBuild(linksModelToCalc,yearsSel,link_techs,vintage)
        $link_availTech(linksModelToCalc,yearsSel,link_techs,vintage)
    - link_linesDecom(linksModelToCalc,yearsSel,link_techs,vintage)
        $link_usedTech(linksModelToCalc,yearsSel,link_techs,vintage);

* // ### Transport Lines Fixed Decommissioning
* // Balances fixed line decommissioning.
* // {Eq_link_linesFixedDecom}
Eq_link_linesFixedDecom(linksModelToCalc,yearsSel,link_techs,vintage)
    $(link_decomTech(linksModelToCalc,yearsSel,link_techs,vintage)
        and not link_techParam(link_techs,vintage,"freeDecom") = 1
        and not link_lineBoundsFixed(linksModelToCalc,yearsSel,link_techs))
    ..
    link_linesDecom(linksModelToCalc,yearsSel,link_techs,vintage)
    =e=
    sum(years$
        (link_availTech(linksModelToCalc,years,link_techs,vintage)
            and years.val > sum(yearsToCalc$sameas(yearsToCalc+1, yearsSel), yearsToCalc.val) - link_techParam(link_techs,vintage,'LifeTime')
            and years.val <= yearsSel.val - link_techParam(link_techs,vintage,'LifeTime')),
        link_linesBuild(linksModelToCalc,years,link_techs,vintage));

* // ### Transport Lines Free Decommissioning
* // Balances free line decommissioning.
* // {Eq_link_linesFreeDecom}
Eq_link_linesFreeDecom(linksModelToCalc,yearsSel,link_techs,vintage)
    $((link_decomTech(linksModelToCalc,yearsSel,link_techs,vintage)
        or link_usedTech(linksModelToCalc,yearsSel,link_techs,vintage))
        and link_techParam(link_techs,vintage,"freeDecom") = 1)
    ..
    sum(years$
          ((link_decomTech(linksModelToCalc,years,link_techs,vintage)
            or link_usedTech(linksModelToCalc,years,link_techs,vintage))
            and years.val < sum(yearsToCalc_a$(ord(yearsToCalc_a)=1), yearsToCalc_a.val)),
        link_linesDecom(linksModelToCalc,years,link_techs,vintage))
    + sum(yearsToCalc$
          ((link_decomTech(linksModelToCalc,yearsToCalc,link_techs,vintage)
            or link_usedTech(linksModelToCalc,yearsToCalc,link_techs,vintage))
            and yearsToCalc.val >= sum(yearsToCalc_a$(ord(yearsToCalc_a)=1), yearsToCalc_a.val)
            and yearsToCalc.val <= yearsSel.val),
        link_linesDecom(linksModelToCalc,yearsToCalc,link_techs,vintage))
    =g=
    sum(years$
          (link_availTech(linksModelToCalc,years,link_techs,vintage)
            and years.val < sum(yearsToCalc$(ord(yearsToCalc)=1), yearsToCalc.val) - link_techParam(link_techs,vintage,'LifeTime')),
        link_linesBuild(linksModelToCalc,years,link_techs,vintage))
    + sum(yearsToCalc$
          (link_availTech(linksModelToCalc,yearsToCalc,link_techs,vintage)
            and yearsToCalc.val >= sum(yearsToCalc_a$(ord(yearsToCalc_a)=1), yearsToCalc_a.val)
            and yearsToCalc.val <= yearsSel.val - link_techParam(link_techs,vintage,'LifeTime')),
        link_linesBuild(linksModelToCalc,yearsToCalc,link_techs,vintage));

* // ### Transport Lines Lower Limit
* // Ensures line capacity lower limits.
* // {Eq_link_linesLowerLimit}
Eq_link_linesLowerLimit(linksModelToCalc,yearsSel,link_techs)
    $(link_linesParam(linksModelToCalc,yearsSel,link_techs,'linesLowerLimit') > 0 )
    ..
    sum(vintage$link_usedTech(linksModelToCalc,yearsSel,link_techs,vintage),
        link_linesTotal(linksModelToCalc,yearsSel,link_techs,vintage))
    =g=
    link_linesParam(linksModelToCalc,yearsSel,link_techs,"linesLowerLimit");

* // ### Transport Lines Upper Limit
* // Ensures line capacity upper limits.
* // {Eq_link_linesUpperLimit}
Eq_link_linesUpperLimit(linksModelToCalc,yearsSel,link_techs)
    $(link_linesParam(linksModelToCalc,yearsSel,link_techs,'linesUpperLimit') >= 0
        and link_linesParam(linksModelToCalc,yearsSel,link_techs,'linesUpperLimit') < +inf )
    ..
    sum(vintage$link_usedTech(linksModelToCalc,yearsSel,link_techs,vintage),
        link_linesTotal(linksModelToCalc,yearsSel,link_techs,vintage))
    =l=
    link_linesParam(linksModelToCalc,yearsSel,link_techs,"linesUpperLimit");

* // ### Transport Lines Total MIP
* // Ensures number of MIP lines.
* // {Eq_link_linesTotalMIP}
Eq_link_linesTotalMIP(linksModelToCalc,yearsSel,link_techs,vintage)
    $(link_usedTech(linksModelToCalc,yearsSel,link_techs,vintage)
        and link_techParam(link_techs,vintage,"mipLines"))
    ..
    link_linesTotal(linksModelToCalc,yearsSel,link_techs,vintage)
    =e=
    link_linesTotal_MIP(linksModelToCalc,yearsSel,link_techs,vintage);

* // ### Transport Lines Flow Along Upper Limit
* // Ensures lines flow along upper limit.
* // {Eq_link_flowAlongUpperLimit}
Eq_link_flowAlongUpperLimit(timeModelSel,linksModelToCalc,yearsSel,link_techs,vintage)
    $link_usedTech(linksModelToCalc,yearsSel,link_techs,vintage)
    ..
    link_flowAlong(timeModelSel,linksModelToCalc,yearsSel,link_techs,vintage)
    =l=
    link_flowProfile(timeModelSel,linksModelToCalc,yearsSel,link_techs,vintage,"along")
    * link_linesTotal(linksModelToCalc,yearsSel,link_techs,vintage)
    * link_techParam(link_techs,vintage,"flowUpperLimit")
    ;

* // ### Transport Lines Flow Against Upper Limit
* // Ensures lines flow against upper limit.
* // {Eq_link_flowAgainstUpperLimit}
Eq_link_flowAgainstUpperLimit(timeModelSel,linksModelToCalc,yearsSel,link_techs,vintage)
    $link_usedTech(linksModelToCalc,yearsSel,link_techs,vintage)
    ..
    link_flowAgainst(timeModelSel,linksModelToCalc,yearsSel,link_techs,vintage)
    =l=
    link_flowProfile(timeModelSel,linksModelToCalc,yearsSel,link_techs,vintage,"against")
    * link_linesTotal(linksModelToCalc,yearsSel,link_techs,vintage)
    * link_techParam(link_techs,vintage,"flowUpperLimit")
    ;

set link_usedOpf(linksModel,years,gridSegments,link_techs,vintage);
link_usedOpf(linksModel,yearsToCalc,gridSegments,link_techs,vintage)
    $(link_usedTech(linksModel,yearsToCalc,link_techs,vintage)
        and gridSegments_dcopf(linksModel,link_techs,gridSegments))
    = yes;

set link_usedOpfLines(linksModel,years,gridSegments);
option link_usedOpfLines < link_usedOpf;

set link_usedOpfSegments(years,gridSegments);
option link_usedOpfSegments < link_usedOpf;

$onVerbatim
$iftheni.opfmethod %opfmethod%==kirchhoff
$offVerbatim
* // ### Transport DC optimal flow cycle flows
* // Optimal flow cycles.
* // {Eq_link_dcopf_cycleFlows}
Eq_link_dcopf_cycleFlows(timeModelSel,yearsSel,cycles,gridSegments)
    $link_usedOpfSegments(yearsSel,gridSegments)
    ..
    sum ((linksModelToCalc,link_techs,vintage)
            $link_usedOpf(linksModelToCalc,yearsSel,gridSegments,link_techs,vintage),
        link_Cmat(cycles,linksModelToCalc,yearsSel,gridSegments)
        * link_dcopf_Xtech(linksModelToCalc,yearsSel,link_techs,vintage,gridSegments)
        * (link_flowAlong(timeModelSel,linksModelToCalc,yearsSel,link_techs,vintage)
            - link_flowAgainst(timeModelSel,linksModelToCalc,yearsSel,link_techs,vintage)) )
    =e=
    0;

$onVerbatim
$elseifi.opfmethod %opfmethod%==angle
$offVerbatim
* // ### Transport DC optimal flow angle flows
* // Angle flows.
* // {Eq_link_dcopf_cycleFlows}
Eq_link_dcopf_angleFlows(timeModelSel,linksModelToCalc,yearsSel,gridSegments)
    $link_usedOpfLines(linksModelToCalc,yearsSel,gridSegments)
    ..
    sum ((link_techs,vintage)
            $link_usedOpf(linksModelToCalc,yearsSel,gridSegments,link_techs,vintage),
        ( link_flowAlong(timeModelSel,linksModelToCalc,yearsSel,link_techs,vintage)
            - link_flowAgainst(timeModelSel,linksModelToCalc,yearsSel,link_techs,vintage) )
        * link_dcopf_Xtech(linksModelToCalc,yearsSel,link_techs,vintage,gridSegments) )
    =e=
    sum ( nodesModelSel,
        - link_incidenceModel(nodesModelSel,linksModelToCalc)
        * link_dcopf_voltageAngle(timeModelSel,nodesModelSel,yearsSel,gridSegments));
$onVerbatim
$endif.opfmethod
$offVerbatim


* ==== model definition ====

Model M_link
/
  Eq_link_linesBalance
  Eq_link_linesFixedDecom
  Eq_link_linesFreeDecom
  Eq_link_linesLowerLimit
  Eq_link_linesUpperLimit
  Eq_link_linesTotalMIP
  Eq_link_flowAlongUpperLimit
  Eq_link_flowAgainstUpperLimit
$onVerbatim
$iftheni.opfmethod %opfmethod%==kirchhoff
$offVerbatim
  Eq_link_dcopf_cycleFlows
$onVerbatim
$elseifi.opfmethod %opfmethod%==angle
$offVerbatim
  Eq_link_dcopf_angleFlows
$onVerbatim
$endif.opfmethod
$offVerbatim
/;
