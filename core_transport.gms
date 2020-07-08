
* ==== declaration of variables ====

integer variables
  transport_linesBuild_MIP(linksModel,years,transport_techs,vintage
    ) "Integer number of transport lines built"
  transport_linesDecom_MIP(linksModel,years,transport_techs,vintage
    ) "Integer number of transport lines decommissioned"

positive variables
  transport_linesBuild(linksModel,years,transport_techs,vintage
    ) "Number of transport lines built"
  transport_linesDecom(linksModel,years,transport_techs,vintage
    ) "Number of transport lines decommissioned"
  transport_linesTotal(linksModel,years,transport_techs,vintage
    ) "Total number of active transport lines in the system"

  transport_flowAlong(timeModel,linksModel,years,transport_techs,vintage,commodity
    ) "Flow along the line for each time step"
  transport_flowAgainst(timeModel,linksModel,years,transport_techs,vintage,commodity
    ) "Flow against the line for each time step (for bidirectional lines)"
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
    optimize            "Allow additional investments"
    /;
table transport_linesParam(linksModel,years,transport_techs,pc_transport_linesParam)
$include %DATADIR%/transport_linesParam.dat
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
$include %DATADIR%/transport_techParam.dat
;

set pc_transport_sizeParam 
    /
    size                "Capacity size and commodity per line."
    losses              "Fixed losses per line independent of distance."
    /;
table transport_sizeParam(transport_techs,vintage,commodity,pc_transport_sizeParam)
$include %DATADIR%/transport_sizeParam.dat
;

set pc_transport_lossParam 
    /
    losses              "Specific losses per line and distance type."
    /;
table transport_lossParam(transport_techs,vintage,distanceType,pc_transport_lossParam)
$include %DATADIR%/transport_lossParam.dat
;

set pc_transport_linkStartEnd
    /
    start               "Region where the link connection starts"
    end                 "Region where the link connection ends"
    /;
table transport_linkStartEnd(linksModel,nodesModel,pc_transport_linkStartEnd)
$include %DATADIR%/transport_linkStartEnd.dat
;

set pc_transport_distanceParam
    /
    distance            "Physical distance between two regions"
    /;
table transport_distanceParam(linksModel,distanceType,pc_transport_distanceParam)
$include %DATADIR%/transport_distanceParam.dat
;
$offEmpty
$onListing


* ==== calculation of mappings ====

* Map latest vintage to years for technologies with lifetime > 0
set transport_availTech(linksModel,years,transport_techs,vintage);
transport_availTech(linksModel,years,transport_techs,vintage)
    $(vintage.val = smax(vintage_a$(vintage_a.val <= years.val
        AND transport_techParam(transport_techs,vintage_a,"lifeTime") > 0), vintage_a.val))
    = yes;

* Remove optimize=0 and linesUpperLimit=0 from available technology map in modelled years
transport_availTech(linksModel,years,transport_techs,vintage)
    $(yearsToCalc(years) 
        AND (     transport_linesParam(linksModel,years,transport_techs,"optimize") = 0
               OR transport_linesParam(linksModel,years,transport_techs,"linesUpperLimit") = 0 ) )
    = no;

* Remove installed=0 from available technology map in non-modelled years
transport_availTech(linksModel,years,transport_techs,vintage)
    $( ( NOT yearsToCalc(years))
        AND transport_linesParam(linksModel,years,transport_techs,"linesBuild") = 0 )
    = no;

* Mapping for used technologies (available technologies during allowed lifetime)
set transport_usedTech(linksModel,years,transport_techs,vintage);
transport_usedTech(linksModel,yearsToCalc,transport_techs,vintage)
    $(vintage.val <= yearsToCalc.val
        AND yearsToCalc.val <= smax(years$transport_availTech(linksModel,years,transport_techs,vintage), 
                                            years.val + transport_techParam(transport_techs,vintage,"lifeTime"))
        ) = yes;

* Mapping for used activities
set transport_usedCom(transport_techs,vintage,commodity);
option transport_usedCom < transport_sizeParam;

set transport_usedTechCom(linksModel,years,transport_techs,vintage,commodity);
transport_usedTechCom(linksModel,years,transport_techs,vintage,commodity)
    $(transport_usedTech(linksModel,years,transport_techs,vintage)
        AND transport_usedCom(transport_techs,vintage,commodity)) 
    = yes;

* Ensure each link has one start and one ending node
set checkLinkStart(linksModel);
checkLinkStart(linksModel)
    = ( sum (nodesModel$(transport_linkStartEnd(linksModel,nodesModel,"start") = 1), 1) <> 1 );
set checkLinkEnd(linksModel);
checkLinkEnd(linksModel)
    = ( sum (nodesModel$(transport_linkStartEnd(linksModel,nodesModel,"end") = 1), 1) <> 1 );
abort$sum(linksModel$(checkLinkStart(linksModel) or checkLinkEnd(linksModel)), 1) "One or more links do not have exactly one starting and one ending node";

* Mapping for links to calculate
set linksModelToCalc(linksModel);
linksModelToCalc(linksModel)
    $(sum (nodesModel$(transport_linkStartEnd(linksModel,nodesModel,"start") = 1 and nodesModelToCalc(nodesModel)), 1) = 1
        AND sum (nodesModel$(transport_linkStartEnd(linksModel,nodesModel,"start") = 1 and nodesModelToCalc(nodesModel)), 1) = 1 )
    = yes;


* ==== definition of variables ====

* Initialise Variables for UnitBuild and UnitDecom (necessary for pathOpt fixing)
transport_linesBuild.l(linksModel,years,transport_techs,vintage) = 0;
transport_linesBuild.l(linksModel,years,transport_techs,vintage)
        $transport_availTech(linksModel,years,transport_techs,vintage)
    = transport_linesParam(linksModel,years,transport_techs,"linesBuild");
transport_linesDecom.l(linksModel,years,transport_techs,vintage) = 0;

* Fix all flow against if only flowUnidirectional is allowed
transport_flowAgainst.fx(timeModel,linksModel,years,transport_techs,vintage,commodity)
    $( transport_usedTech(linksModel,years,transport_techs,vintage)
        AND transport_techParam(transport_techs,vintage,"flowUnidirectional") )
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

  Eq_transport_flowAlongUpperLimit(timeModel,linksModel,years,transport_techs,vintage,commodity
    ) "Upper bound for the flow along the lines."
  Eq_transport_flowAgainstUpperLimit(timeModel,linksModel,years,transport_techs,vintage,commodity
    ) "Upper bound for the  total flow."
  ;


* ==== equation definition ====

Eq_transport_linesBalance(linksModel,yearsSel,transport_techs,vintage)
    $transport_usedTech(linksModel,yearsSel,transport_techs,vintage)
    ..
    transport_linesTotal(linksModel,yearsSel,transport_techs,vintage) 
    =e=
     sum(years$(years.val <= yearsSel.val ), 
        (  transport_linesBuild(linksModel,years,transport_techs,vintage)
                $transport_availTech(linksModel,years,transport_techs,vintage)
         - transport_linesDecom(linksModel,years,transport_techs,vintage)
                $transport_usedTech(linksModel,years,transport_techs,vintage)
          ));

Eq_transport_linesFixedDecom(linksModel,yearsSel,transport_techs,vintage)
    $( transport_usedTech(linksModel,yearsSel,transport_techs,vintage)
        AND NOT transport_techParam(transport_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - transport_techParam(transport_techs,vintage,'LifeTime')), 
        transport_linesBuild(linksModel,years,transport_techs,vintage)
            $transport_availTech(linksModel,years,transport_techs,vintage)) 
    =e=
    sum(years$(years.val <= yearsSel.val), 
        transport_linesDecom(linksModel,years,transport_techs,vintage)
            $transport_usedTech(linksModel,years,transport_techs,vintage));

Eq_transport_linesFreeDecom(linksModel,yearsSel,transport_techs,vintage)
    $( transport_usedTech(linksModel,yearsSel,transport_techs,vintage)
        AND transport_techParam(transport_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - transport_techParam(transport_techs,vintage,'LifeTime')), 
        transport_linesBuild(linksModel,years,transport_techs,vintage)
            $transport_availTech(linksModel,years,transport_techs,vintage)) 
    =l=
    sum(years$(years.val <= yearsSel.val), 
        transport_linesDecom(linksModel,years,transport_techs,vintage)
            $transport_usedTech(linksModel,years,transport_techs,vintage));

Eq_transport_linesLowerLimit(linksModel,yearsSel,transport_techs)
    $(transport_linesParam(linksModel,yearsSel,transport_techs,'linesLowerLimit') > 0 )
    ..
    sum(vintage$transport_usedTech(linksModel,yearsSel,transport_techs,vintage),
        transport_linesTotal(linksModel,yearsSel,transport_techs,vintage))
    =g=
    transport_linesParam(linksModel,yearsSel,transport_techs,"linesLowerLimit");

Eq_transport_linesUpperLimit(linksModel,yearsSel,transport_techs)
    $(transport_linesParam(linksModel,yearsSel,transport_techs,'linesUpperLimit') >= 0 )
    ..
    sum(vintage$transport_usedTech(linksModel,yearsSel,transport_techs,vintage),
        transport_linesTotal(linksModel,yearsSel,transport_techs,vintage))
    =l=
    transport_linesParam(linksModel,yearsSel,transport_techs,"linesUpperLimit");


Eq_transport_flowAlongUpperLimit(timeModelSel,linksModel,yearsSel,transport_techs,vintage,commodity)
    $transport_usedTechCom(linksModel,yearsSel,transport_techs,vintage,commodity)
    ..
    transport_flowAlong(timeModelSel,linksModel,yearsSel,transport_techs,vintage,commodity)
    =l=
    transport_techParam(transport_techs,vintage,"flowUpperLimit")
    * transport_sizeParam(transport_techs,vintage,commodity,"size")
    * transport_linesTotal(linksModel,yearsSel,transport_techs,vintage);


Eq_transport_flowAgainstUpperLimit(timeModelSel,linksModel,yearsSel,transport_techs,vintage,commodity)
    $transport_usedTechCom(linksModel,yearsSel,transport_techs,vintage,commodity)
    ..
    transport_flowAgainst(timeModelSel,linksModel,yearsSel,transport_techs,vintage,commodity)
    =l=
    transport_techParam(transport_techs,vintage,"flowUpperLimit")
    * transport_sizeParam(transport_techs,vintage,commodity,"size")
    * transport_linesTotal(linksModel,yearsSel,transport_techs,vintage);


* ==== model definition ====

Model M_core_transport
/
  Eq_transport_linesBalance
  Eq_transport_linesFixedDecom
  Eq_transport_linesFreeDecom
  Eq_transport_linesLowerLimit
  Eq_transport_linesUpperLimit
  Eq_transport_flowAlongUpperLimit
  Eq_transport_flowAgainstUpperLimit
/;
