
* ==== declaration of variables ====

integer variables
  converter_unitsBuild_MIP(nodesModel,converter_techs,years,vintage
    ) "Number of built units [# units]" 
  converter_unitsDecom_MIP(nodesModel,converter_techs,years,vintage
    ) "Number of decommissioned units [# units]"

positive variables
  converter_unitsBuild(nodesModel,converter_techs,years,vintage
    ) "Number of converter unitsbuilt" 
  converter_unitsDecom(nodesModel,converter_techs,years,vintage
    ) "Number of converter units decommissioned"
  converter_unitsTotal(nodesModel,converter_techs,years,vintage
    ) "Cumulative number of converter units in the system"
    
  converter_activity(timeModel,nodesModel,converter_techs,years,vintage,activity
    ) "Activation level per unit and activity as a factor between 0 and 1"
  ;


* ==== collect input data from future interface modules ====
$offlisting
set pc_converter_capacityParam 
    /
    unitsBuild          "Exogenous given units to be built in a given year", 
    unitsLowerLimit     "Lower limit on total units for all vintage classes", 
    unitsUpperLimit     "Upper limit on total number of units of all vintage classes", 
    unitsDelta          "Maximum allowed delta of units per year",
    optimize            "Allow additional investments"
    /;
table converter_capacityParam(nodesModel,converter_techs,years,pc_converter_capacityParam)
$include data/converter_capacityParam.dat
;

set pc_converter_techParam 
    /
    lifeTime            "Technical lifetime of the unit for calculating decommissioning.",
    allowDecom          "Allow decommissioning of the unit before the end of the technical life time.",
    mipUnits            "Model the units of the technology as integer values.",
    activityLowerLimit  "Lower limit for the sum of all activity factors.",
    activityUpperLimit  "Upper limit for the sum of all activity factors."
    /;
table converter_techParam(converter_techs,vintage,pc_converter_techParam)
$include data/converter_techParam.dat
;

set pc_converter_activityParam 
    / 
    coefficient         "Coefficent for commodities. Negative values indicate inputs, postive values outputs."
    /;
table converter_activityParam(converter_techs,vintage,activity,commodity,pc_converter_activityParam)
$include data/converter_activityParam.dat
;
$onlisting


* ==== calculation of mappings ====

* Map latest vintage to years for technologies with lifetime > 0
SET converter_availTech(nodesModel,converter_techs,years,vintage);
converter_availTech(nodesModel,converter_techs,years,vintage)
    $(vintage.val = smax(vintage_a$(vintage_a.val <= years.val
        AND converter_techParam(converter_techs,vintage_a,"lifeTime") > 0), vintage_a.val))
    = yes;

* Remove optimize=0 and unitsUpperLimit=0 from available technology map in modelled years
converter_availTech(nodesModel,converter_techs,years,vintage)
    $(yearsToCalc(years) 
        AND (     converter_capacityParam(nodesModel,converter_techs,years,"optimize") = 0
               OR converter_capacityParam(nodesModel,converter_techs,years,"unitsUpperLimit") = 0 ) )
    = no;
    
* Remove installed=0 from available technology map in non-modelled years
converter_availTech(nodesModel,converter_techs,years,vintage)
    $( ( NOT yearsToCalc(years))
        AND converter_capacityParam(nodesModel,converter_techs,years,"unitsBuild") = 0 )
    = no;
    

* Mapping for used technologies (available technologies during allowed lifetime)
SET converter_usedTech(nodesModel,converter_techs,years,vintage);
converter_usedTech(nodesModel,converter_techs,yearsToCalc,vintage)
    $(vintage.val <= yearsToCalc.val
        AND yearsToCalc.val <= smax(years$converter_availTech(nodesModel,converter_techs,years,vintage), 
                                            years.val + converter_techParam(converter_techs,vintage,"lifeTime"))
        ) = yes;

* Mapping for used activities and commodities
SET converter_usedActCom(converter_techs,vintage,activity,commodity);
option converter_usedActCom < converter_activityParam;

SET converter_usedAct(converter_techs,vintage,activity);
option converter_usedAct < converter_usedActCom;

SET converter_usedCom(converter_techs,vintage,commodity);
option converter_usedCom < converter_usedActCom;

SET converter_usedTechAct(nodesModel,converter_techs,years,vintage,activity);
converter_usedTechAct(nodesModel,converter_techs,years,vintage,activity)
    $(converter_usedTech(nodesModel,converter_techs,years,vintage)
        AND converter_usedAct(converter_techs,vintage,activity)) 
    = yes;


* ==== definition of variables ====

* Initialise Variables for UnitBuild and UnitDecom (necessary for pathOpt fixing)
converter_unitsBuild.l(nodesModel,converter_techs,years,vintage) = 0;
converter_unitsBuild.l(nodesModel,converter_techs,years,vintage)
        $converter_availTech(nodesModel,converter_techs,years,vintage)
    = converter_capacityParam(nodesModel,converter_techs,years,"unitsBuild");
converter_unitsDecom.l(nodesModel,converter_techs,years,vintage) = 0;


* ==== declaration of equations ====
    
equations
  Eq_converter_unitsBalance(nodesModel,converter_techs,years,vintage
    ) "Ensures the units balance over the planning period."
  Eq_converter_unitsFixedDecom(nodesModel,converter_techs,years,vintage
    ) "Restricts the fixed decommissioning of units over the planning period."
  Eq_converter_unitsFreeDecom(nodesModel,converter_techs,years,vintage
    ) "Restricts the free decommissioning of units over the planning period."
  Eq_converter_unitsUpperLimit(nodesModel,converter_techs,years
    ) "Upper bound for the total number of units."
  Eq_converter_unitsLowerLimit(nodesModel,converter_techs,years
    ) "Lower bound for the total number of units."
     
  Eq_converter_activityUpperLimit(timeModel,nodesModel,converter_techs,years,vintage
    ) "Upper bound for the total number of units."
  Eq_converter_activityLowerLimit(timeModel,nodesModel,converter_techs,years,vintage
    ) "Lower bound for the total number of units."
  ;


* ==== equation definition ====

Eq_converter_unitsBalance(nodesModelSel,converter_techs,yearsSel,vintage)
        $converter_usedTech(nodesModelSel,converter_techs,yearsSel,vintage)
    ..
    converter_unitsTotal(nodesModelSel,converter_techs,yearsSel,vintage) 
    =e= 
     sum(years$(years.val <= yearsSel.val ), 
        (  converter_unitsBuild(nodesModelSel,converter_techs,years,vintage)
                $converter_availTech(nodesModelSel,converter_techs,years,vintage)
         - converter_unitsDecom(nodesModelSel,converter_techs,years,vintage)
                $converter_usedTech(nodesModelSel,converter_techs,years,vintage)
          ));

Eq_converter_unitsFixedDecom(nodesModelSel,converter_techs,yearsSel,vintage)
    $( converter_usedTech(nodesModelSel,converter_techs,yearsSel,vintage)
        AND NOT converter_techParam(converter_techs,vintage,"allowDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - converter_techParam(converter_techs,vintage,'LifeTime')), 
        converter_unitsBuild(nodesModelSel,converter_techs,years,vintage)$converter_availTech(nodesModelSel,converter_techs,years,vintage)) 
    =e=
    sum(years$(years.val <= yearsSel.val), 
        converter_unitsDecom(nodesModelSel,converter_techs,years,vintage)$converter_usedTech(nodesModelSel,converter_techs,years,vintage));

Eq_converter_unitsFreeDecom(nodesModelSel,converter_techs,yearsSel,vintage)
    $( converter_usedTech(nodesModelSel,converter_techs,yearsSel,vintage)
        AND converter_techParam(converter_techs,vintage,"allowDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - converter_techParam(converter_techs,vintage,'LifeTime')), 
        converter_unitsBuild(nodesModelSel,converter_techs,years,vintage)$converter_availTech(nodesModelSel,converter_techs,years,vintage)) 
    =l=
    sum(years$(years.val <= yearsSel.val), 
        converter_unitsDecom(nodesModelSel,converter_techs,years,vintage)$converter_usedTech(nodesModelSel,converter_techs,years,vintage));
    
Eq_converter_unitsUpperLimit(nodesModelSel,converter_techs,yearsSel)
        $(converter_capacityParam(nodesModelSel,converter_techs,yearsSel,'unitsUpperLimit') >= 0)
    ..
    sum(vintage$converter_usedTech(nodesModelSel,converter_techs,yearsSel,vintage),
        converter_unitsTotal(nodesModelSel,converter_techs,yearsSel,vintage))
    =l= 
    converter_capacityParam(nodesModelSel,converter_techs,yearsSel,"unitsUpperLimit");

Eq_converter_unitsLowerLimit(nodesModelSel,converter_techs,yearsSel)
        $(converter_capacityParam(nodesModelSel,converter_techs,yearsSel,'unitsLowerLimit') > 0)
    ..
    sum(vintage$converter_usedTech(nodesModelSel,converter_techs,yearsSel,vintage),
        converter_unitsTotal(nodesModelSel,converter_techs,yearsSel,vintage))
    =g= 
    converter_capacityParam(nodesModelSel,converter_techs,yearsSel,"unitsLowerLimit");


Eq_converter_activityLowerLimit(timeModelSel,nodesModelSel,converter_techs,yearsSel,vintage)
    $(converter_usedTech(nodesModelSel,converter_techs,yearsSel,vintage)
        AND converter_techParam(converter_techs,vintage,"activityLowerLimit") > 0 )
    ..
    sum(activity$converter_usedAct(converter_techs,vintage,activity),
        converter_activity(timeModelSel,nodesModelSel,converter_techs,yearsSel,vintage,activity) 
    )
    =g=
    converter_techParam(converter_techs,vintage,"activityLowerLimit")
    * converter_unitsTotal(nodesModelSel,converter_techs,yearsSel,vintage);

Eq_converter_activityUpperLimit(timeModelSel,nodesModelSel,converter_techs,yearsSel,vintage)
    $(converter_usedTech(nodesModelSel,converter_techs,yearsSel,vintage))
    ..
    sum(activity$converter_usedAct(converter_techs,vintage,activity),
        converter_activity(timeModelSel,nodesModelSel,converter_techs,yearsSel,vintage,activity)
    )
    =l=
    converter_techParam(converter_techs,vintage,"activityUpperLimit")
    * converter_unitsTotal(nodesModelSel,converter_techs,yearsSel,vintage);


* ==== model definition ====

Model M_core_converter
/
  Eq_converter_unitsBalance
  Eq_converter_unitsFixedDecom
  Eq_converter_unitsFreeDecom
  Eq_converter_unitsUpperLimit
  Eq_converter_unitsLowerLimit
  Eq_converter_activityUpperLimit
  Eq_converter_activityLowerLimit
/;
