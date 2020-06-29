
* ==== declaration of variables ====

integer variables
  transport_linesBuild_MIP(nodesModel,nodesModel,years,transport_techs,vintage
    ) "Integer number of transport lines built"
  transport_linesDecom_MIP(nodesModel,nodesModel,years,transport_techs,vintage
    ) "Integer number of transport lines decommissioned"

positive variables
  transport_linesBuild(nodesModel,nodesModel,years,transport_techs,vintage
    ) "Number of transport lines built"
  transport_linesDecom(nodesModel,nodesModel,years,transport_techs,vintage
    ) "Number of transport lines decommissioned"
  transport_linesTotal(nodesModel,nodesModel,years,transport_techs,vintage
    ) "Total number of active transport lines in the system"

  transport_flow(timeModel,nodesModel,nodesModel,years,transport_techs,vintage,commodity
    ) "Line flow for each time step"
  ;


* ==== collect input data from future interface modules ====
$offlisting
$onEmpty
set pc_transport_linesParam
    /
    linesBuild          "Exogenous given lines to be built in a given year",
    linesLowerLimit     "Lower limit on total lines for all vintage classes",
    linesUpperLimit     "Upper limit on total number of lines of all vintage classes",
    linesDelta          "Maximum allowed delta of lines per year",
    optimize            "Allow additional investments"
    /;
table transport_linesParam(nodesModel,nodesModel,years,transport_techs,pc_transport_linesParam)
$include %DATADIR%/transport_linesParam.dat
;

set pc_transport_techParam
    /
    lifeTime            "Technical lifetime of the unit for calculating decommissioning.",
    freeDecom           "Allow decommissioning of the unit before the end of the technical life time.",
    symmetricNetwork    "Allow lines to be used bidirectional",
    mipLines            "Model the lines of the technology as integer values.",
    flowLowerLimit      "Lower limit for the flow factor per line.",
    flowUpperLimit      "Upper limit for the flow factor per line."
    /;
table transport_techParam(transport_techs,vintage,pc_transport_techParam)
$include %DATADIR%/transport_techParam.dat
;

set pc_transport_distanceParam
    /
    distance            "Physical distance between two regions"
    /;
table transport_distanceParam(nodesModel,nodesModel,distanceType,pc_transport_distanceParam)
$include %DATADIR%/transport_distanceParam.dat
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
$offEmpty
$onlisting


* ==== calculation of mappings ====

* Map latest vintage to years for technologies with lifetime > 0
SET transport_availTech(nodesModel,nodesModel_a,years,transport_techs,vintage);
transport_availTech(nodesModel,nodesModel_a,years,transport_techs,vintage)
    $(vintage.val = smax(vintage_a$(vintage_a.val <= years.val
        AND transport_techParam(transport_techs,vintage_a,"lifeTime") > 0), vintage_a.val))
    = yes;

* Remove links with same start and end region
transport_availTech(nodesModel,nodesModel_a,years,transport_techs,vintage)
    $SAMEAS(nodesModel, nodesModel_a)
    = no;

* Remove optimize=0 and linesUpperLimit=0 from available technology map in modelled years
transport_availTech(nodesModel,nodesModel_a,years,transport_techs,vintage)
    $(yearsToCalc(years) 
        AND (     transport_linesParam(nodesModel,nodesModel_a,years,transport_techs,"optimize") = 0
               OR transport_linesParam(nodesModel,nodesModel_a,years,transport_techs,"linesUpperLimit") = 0 ) )
    = no;

* Remove installed=0 from available technology map in non-modelled years
transport_availTech(nodesModel,nodesModel_a,years,transport_techs,vintage)
    $( ( NOT yearsToCalc(years))
        AND transport_linesParam(nodesModel,nodesModel_a,years,transport_techs,"linesBuild") = 0 )
    = no;

* Mapping for used technologies (available technologies during allowed lifetime)
SET transport_usedTech(nodesModel,nodesModel_a,years,transport_techs,vintage);
transport_usedTech(nodesModel,nodesModel_a,yearsToCalc,transport_techs,vintage)
    $(vintage.val <= yearsToCalc.val
        AND yearsToCalc.val <= smax(years$transport_availTech(nodesModel,nodesModel_a,years,transport_techs,vintage), 
                                            years.val + transport_techParam(transport_techs,vintage,"lifeTime"))
        ) = yes;

* Mapping for used activities
SET transport_usedCom(transport_techs,vintage,commodity);
option transport_usedCom < transport_sizeParam;

SET transport_usedTechCom(nodesModel,nodesModel_a,years,transport_techs,vintage,commodity);
transport_usedTechCom(nodesModel,nodesModel_a,years,transport_techs,vintage,commodity)
    $(transport_usedTech(nodesModel,nodesModel_a,years,transport_techs,vintage)
        AND transport_usedCom(transport_techs,vintage,commodity)) 
    = yes;
    

* ==== definition of variables ====

* Initialise Variables for UnitBuild and UnitDecom (necessary for pathOpt fixing)
transport_linesBuild.l(nodesModel,nodesModel,years,transport_techs,vintage) = 0;
transport_linesBuild.l(nodesModel,nodesModel,years,transport_techs,vintage)
        $transport_availTech(nodesModel,nodesModel,years,transport_techs,vintage)
    = transport_linesParam(nodesModel,nodesModel,years,transport_techs,"linesBuild");
transport_linesDecom.l(nodesModel,nodesModel,years,transport_techs,vintage) = 0;


* ==== declaration of equations ====

equations
  Eq_transport_linesBalance(nodesModel,nodesModel,years,transport_techs,vintage
    ) "Ensures the lines balance over the planning period."
  Eq_transport_linesFixedDecom(nodesModel,nodesModel,years,transport_techs,vintage
    ) "Restricts the fixed decommissioning of lines over the planning period."
  Eq_transport_linesFreeDecom(nodesModel,nodesModel,years,transport_techs,vintage
    ) "Restricts the free decommissioning of lines over the planning period."
  Eq_transport_linesUpperLimit(nodesModel,nodesModel,years,transport_techs
    ) "Upper bound for the total number of lines."
  Eq_transport_linesLowerLimit(nodesModel,nodesModel,years,transport_techs
    ) "Lower bound for the total number of lines."
     
  Eq_transport_flowUpperLimit(timeModel,nodesModel,nodesModel,years,transport_techs,vintage,commodity
    ) "Upper bound for the total flow."
  Eq_transport_flowLowerLimit(timeModel,nodesModel,nodesModel,years,transport_techs,vintage,commodity
    ) "Lower bound for the total flow."
  ;


* ==== equation definition ====

Eq_transport_linesBalance(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage)
    $( transport_usedTech(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage)
        AND nodesModelSel(nodesModel) AND nodesModelSel(nodesModel_a) )
    ..
    transport_linesTotal(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage) 
    =e=
     sum(years$(years.val <= yearsSel.val ), 
        (  transport_linesBuild(nodesModel,nodesModel_a,years,transport_techs,vintage)
                $transport_availTech(nodesModel,nodesModel_a,years,transport_techs,vintage)
         - transport_linesDecom(nodesModel,nodesModel_a,years,transport_techs,vintage)
                $transport_usedTech(nodesModel,nodesModel,years,transport_techs,vintage)
          ));

Eq_transport_linesFixedDecom(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage)
    $( transport_usedTech(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage)
        AND nodesModelSel(nodesModel) AND nodesModelSel(nodesModel_a)
        AND NOT transport_techParam(transport_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - transport_techParam(transport_techs,vintage,'LifeTime')), 
        transport_linesBuild(nodesModel,nodesModel_a,years,transport_techs,vintage)
            $transport_availTech(nodesModel,nodesModel_a,years,transport_techs,vintage)) 
    =e=
    sum(years$(years.val <= yearsSel.val), 
        transport_linesDecom(nodesModel,nodesModel_a,years,transport_techs,vintage)
            $transport_usedTech(nodesModel,nodesModel_a,years,transport_techs,vintage));

Eq_transport_linesFreeDecom(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage)
    $( transport_usedTech(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage)
        AND nodesModelSel(nodesModel) AND nodesModelSel(nodesModel_a)
        AND transport_techParam(transport_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - transport_techParam(transport_techs,vintage,'LifeTime')), 
        transport_linesBuild(nodesModel,nodesModel_a,years,transport_techs,vintage)
            $transport_availTech(nodesModel,nodesModel_a,years,transport_techs,vintage)) 
    =l=
    sum(years$(years.val <= yearsSel.val), 
        transport_linesDecom(nodesModel,nodesModel_a,years,transport_techs,vintage)
            $transport_usedTech(nodesModel,nodesModel_a,years,transport_techs,vintage));

Eq_transport_linesLowerLimit(nodesModel,nodesModel_a,yearsSel,transport_techs)
    $(transport_linesParam(nodesModel,nodesModel_a,yearsSel,transport_techs,'linesLowerLimit') > 0
        AND nodesModelSel(nodesModel) AND nodesModelSel(nodesModel_a) )
    ..
    sum(vintage$transport_usedTech(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage),
        transport_linesTotal(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage))
    =g= 
    transport_linesParam(nodesModel,nodesModel_a,yearsSel,transport_techs,"linesLowerLimit");
    
Eq_transport_linesUpperLimit(nodesModel,nodesModel_a,yearsSel,transport_techs)
    $(transport_linesParam(nodesModel,nodesModel_a,yearsSel,transport_techs,'linesUpperLimit') >= 0
        AND nodesModelSel(nodesModel) AND nodesModelSel(nodesModel_a) )
    ..
    sum(vintage$transport_usedTech(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage),
        transport_linesTotal(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage))
    =l= 
    transport_linesParam(nodesModel,nodesModel_a,yearsSel,transport_techs,"linesUpperLimit");


Eq_transport_flowLowerLimit(timeModelSel,nodesModel,nodesModel_a,yearsSel,transport_techs,vintage,commodity)
    $( ( transport_usedTechCom(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage,commodity)
        OR ( transport_usedTechCom(nodesModel_a,nodesModel,yearsSel,transport_techs,vintage,commodity)
            AND transport_techParam(transport_techs,vintage,"symmetricNetwork") = 1 ) )
        AND nodesModelSel(nodesModel) AND nodesModelSel(nodesModel_a) )
    ..
    transport_flow(timeModelSel,nodesModel,nodesModel_a,yearsSel,transport_techs,vintage,commodity)
    =g=
    transport_techParam(transport_techs,vintage,"flowLowerLimit")
    * transport_sizeParam(transport_techs,vintage,commodity,"size")
    * ( transport_linesTotal(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage)
        + transport_techParam(transport_techs,vintage,"symmetricNetwork")
            * transport_linesTotal(nodesModel_a,nodesModel,yearsSel,transport_techs,vintage) );


Eq_transport_flowUpperLimit(timeModelSel,nodesModel,nodesModel_a,yearsSel,transport_techs,vintage,commodity)
    $( ( transport_usedTechCom(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage,commodity)
        OR ( transport_usedTechCom(nodesModel_a,nodesModel,yearsSel,transport_techs,vintage,commodity)
            AND transport_techParam(transport_techs,vintage,"symmetricNetwork") = 1 ) )
        AND nodesModelSel(nodesModel) AND nodesModelSel(nodesModel_a) )
    ..
    transport_flow(timeModelSel,nodesModel,nodesModel_a,yearsSel,transport_techs,vintage,commodity)
    =l=
    transport_techParam(transport_techs,vintage,"flowUpperLimit")
    * transport_sizeParam(transport_techs,vintage,commodity,"size")
    * ( transport_linesTotal(nodesModel,nodesModel_a,yearsSel,transport_techs,vintage)
        + transport_techParam(transport_techs,vintage,"symmetricNetwork")
            * transport_linesTotal(nodesModel_a,nodesModel,yearsSel,transport_techs,vintage) );
    

* ==== model definition ====

Model M_core_transport
/
  Eq_transport_linesBalance
  Eq_transport_linesFixedDecom
  Eq_transport_linesFreeDecom
  Eq_transport_linesLowerLimit
  Eq_transport_linesUpperLimit
  Eq_transport_flowLowerLimit
  Eq_transport_flowUpperLimit
/;
