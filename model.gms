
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
    
  converter_activity(nodesModel,converter_techs,years,vintage,activity
    ) "Activation level per unit and activity as a factor between 0 and 1"
  ;

* ==== collect input data from interface modules

set pc_converter_capacityParam 
    /
    unitsBuild          "Exogenous given units to be built in a given year", 
    unitsLowerLimit     "Lower limit on total units for all vintage classes", 
    unitsUpperLimit     "Upper limit on total number of units of all vintage classes", 
    unitsDelta          "Maximum allowed delta of units per year",
    optimize            "Allow additional investments"
    /;
table converter_capacityParam(nodesModel,converter_techs,years,pc_converter_capacityParam)
$include converter_capacityParam.dat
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
$include converter_techParam.dat
;


set pc_converter_activityParam 
    / 
    coefficient         "Coefficent for commodities. Negative values indicate inputs, postive values outputs."
    /;
table converter_activityParam(converter_techs,vintage,activity,commodity,pc_converter_activityParam)
$include converter_activityParam.dat
;

* ==== calculation of mappings ====

* Map latest vintage to years for technologies with lifetime > 0
SET converter_availTech(nodesModel,converter_techs,years,vintage);
converter_availTech(nodesModel,converter_techs,years,vintage)
    $(vintage.val = smax(vintage_a$(vintage_a.val <= years.val
        AND converter_techParam(converter_techs,vintage,"lifeTime") > 0), vintage_a.val))
    = yes;

* Remove optimize=0 and unitsUpperLimit=0 from available technology map in modelled years
converter_availTech(nodesModel,converter_techs,years,vintage)
    $(yearsToCalc(years) AND
       (     converter_capacityParam(nodesModel,converter_techs,years,"optimize") = 0
          OR converter_capacityParam(nodesModel,converter_techs,years,"unitsUpperLimit") = 0 ) )
    = no;

* Remove installed=0 from available technology map in non-modelled years
converter_availTech(nodesModel,converter_techs,years,vintage)
    $( NOT yearsToCalc(years) AND
            converter_capacityParam(nodesModel,converter_techs,years,"unitsBuild") = 0 )
    = no;

* Mapping for used technologies (available technologies during allowed lifetime)
SET converter_usedTech(nodesModel,converter_techs,years,vintage);
converter_usedTech(nodesModel,converter_techs,yearsToCalc,vintage)
    $(vintage.val <= yearsToCalc.val
        AND yearsToCalc.val <= smax(years$converter_availTech(nodesModel,converter_techs,years,vintage), 
                                            years.val + converter_techParam(converter_techs,vintage,"lifeTime"))
        ) = yes;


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
     
  Eq_converter_activityUpperLimit(nodesModel,converter_techs,years,vintage
    ) "Upper bound for the total number of units."
  Eq_converter_activityLowerLimit(nodesModel,converter_techs,years,vintage
    ) "Lower bound for the total number of units."
  ;


* ==== definition of equations ====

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
        $converter_usedTech(nodesModelSel,converter_techs,yearsSel,vintage) 
    ..
    sum(years$(years.val <= yearsSel.val - converter_techParam(converter_techs,vintage,'LifeTime')), 
        converter_unitsBuild(nodesModelSel,converter_techs,years,vintage)$converter_availTech(nodesModelSel,converter_techs,years,vintage)) 
    =e=
    sum(years$(years.val <= yearsSel.val), 
        converter_unitsDecom(nodesModelSel,converter_techs,years,vintage)$converter_usedTech(nodesModelSel,converter_techs,years,vintage));

Eq_converter_unitsFreeDecom(nodesModelSel,converter_techs,yearsSel,vintage)
        $converter_usedTech(nodesModelSel,converter_techs,yearsSel,vintage) 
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

$stop


Eq_convBase_generatorMaxGenLimit(timeModelSE,nodesModelSel,converter_techs,yearsSel,vintage)
    $convBase_usedTech(nodesModelSel,converter_techs,yearsSel,vintage)
    ..
    convBase_generation(timeModelSE,nodesModelSel,converter_techs,yearsSel,vintage)
	+ convBase_posOpReserve(timeModelSE,nodesModelSel,converter_techs,yearsSel,vintage)
    =l=
    convBase_totalCapacity(nodesModelSel,converter_techs,yearsSel,vintage)
    * ConvBase_technology(converter_techs,vintage,'EffNetto')
    / ConvBase_technology(converter_techs,vintage,'EffBrutto')
    * ConvBase_technology(converter_techs,vintage,'Availability')
	;


Eq_convBase_generatorMustRun(timeModelSE,nodesModelSel,converter_techs,yearsSel,vintage)
    $convBase_generatorMustRun_map(nodesModelSel,converter_techs,yearsSel,vintage)
    ..
    convBase_generation(timeModelSE,nodesModelSel,converter_techs,yearsSel,vintage)
    =g=
	convBase_totalCapacity(nodesModelSel,converter_techs,yearsSel,vintage)
	*  ConvBase_technology( converter_techs, vintage, 'MustRunFactor');    

* Equation which allows the definition of a minimum FLH for each technology
SET convBase_minimalFLH_map(nodesModel,converter_techs,years,vintage);
convBase_minimalFLH_map(nodesModelSel,converter_techs,yearsToCalc,vintage)
    = (convBase_usedTech(nodesModelSel,converter_techs,yearsToCalc,vintage)
        AND ConvBase_technology(converter_techs,vintage,'minimalFLH')  > 0 );
        
Eq_convBase_minimalFLH(nodesModelSel,converter_techs,yearsSel,vintage)  
    $convBase_minimalFLH_map(nodesModelSel,converter_techs,yearsSel,vintage)
    ..
    SUM (timeModelSE,convBase_generation(timeModelSE,nodesModelSel,converter_techs,yearsSel,vintage)
    * TimeMIntLen(timeModelSE) )
    * 365 / %numberOfDaysAnalyzed%
    =g=
    ConvBase_technology(converter_techs,vintage,'minimalFLH') 
    * convBase_totalCapacity(nodesModelSel,converter_techs,yearsSel,vintage)
    * ConvBase_technology(converter_techs,vintage,'EffNetto')
    / ConvBase_technology(converter_techs,vintage,'EffBrutto');
    
SET convBase_Costs_map( converter_techs );
convBase_Costs_map( converter_techs )
    $(sum((nodesModelSel,yearsToCalc,vintage), convBase_usedTech( nodesModelSel, converter_techs, yearsToCalc,vintage))) = yes;
    

Eq_convBase_fuelConsumptionAnnualPerFuel(timeModelSE,nodesModelSel,fuels_fuelTypes,converter_techs,yearsSel)
    $(convBase_techToFuelMap(converter_techs,fuels_fuelTypes) AND convBase_usedTechForNode(nodesModelSel, converter_techs))
    ..
    fuelsAACost_fuelConsumption(timeModelSE,nodesModelSel,fuels_fuelTypes,converter_techs,yearsSel)
    =e=   
    SUM(vintage$convBase_usedTech(nodesModelSel,converter_techs,yearsSel,vintage), 
        convBase_generation(timeModelSE,nodesModelSel,converter_techs,yearsSel,vintage)
        / ConvBase_technology(converter_techs,vintage,'EffNetto') ) ;


$IFTHEN.useTaW "%convBase_useTaW%" == "1"
Eq_convBase_TaWPosPC(timeModel,nodesModelSel,converter_techs,yearsSel,vintage)
        $(timeModelSE(timeModel) AND convBase_usedTech(nodesModelSel,converter_techs,yearsSel,vintage))
        ..
        convBase_TaWPosPC(timeModel,nodesModelSel,converter_techs,yearsSel,vintage) 
        =g=
        convBase_generation(timeModel,nodesModelSel,converter_techs,yearsSel,vintage)
        - convBase_generation(timeModel--1,nodesModelSel,converter_techs,yearsSel,vintage) 
        ;

Eq_convBase_TaWNegPC (timeModel,nodesModelSel,converter_techs,yearsSel,vintage)
        $(timeModelSE(timeModel) AND convBase_usedTech(nodesModelSel,converter_techs,yearsSel,vintage))
        ..
        convBase_TaWNegPC(timeModel,nodesModelSel,converter_techs,yearsSel,vintage) 
        =g=
        - (convBase_generation(timeModel,nodesModelSel,converter_techs,yearsSel,vintage)
            - convBase_generation(timeModel--1,nodesModelSel,converter_techs,yearsSel,vintage) ) 
            ;
$ENDIF.useTaW

  
* *-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* Definition of cost equations

Eq_convBase_investmentCosts(yearsSel) ..
    convBase_investmentCosts(yearsSel)
    =e= 
    1000 * sum(convBase_usedTech(nodesModelSel,converter_techs,years,vintage)$(years.val <= yearsSel.val 
            AND years.val + convBase_technology(converter_techs,vintage,"AmorTime") > yearsSel.val),
        convBase_unitsBuild(nodesModelSel,converter_techs,years,vintage)$convBase_availTech(nodesModelSel,converter_techs,years,vintage)
            * ConvBase_technology(converter_techs,vintage,'UnitCapacity') / 1000
            * ConvBase_technology(converter_techs,vintage,"Invest")
            * ConvBase_annuityFactor(converter_techs,vintage)
            * %numberOfDaysAnalyzed% / 365);
        

Eq_convBase_operationalCosts_OMVar(yearsSel) ..
  convBase_operationalCosts_OMVar( yearsSel ) 
	=e=
	1000 * 
        SUM ( (timeModelSE,convBase_usedTech(nodesModelSel,converter_techs,yearsSel,vintage)),
                  TimeMIntLen(timeModelSE) *
                    convBase_generation(timeModelSE,nodesModelSel,converter_techs,yearsSel,vintage)
                    * ConvBase_technology(converter_techs,vintage,"OMVar")

$IFTHEN.useTaW "%convBase_useTaW%" == "1"
                  + 
                  TimeMIntLen(timeModelSE) *
                    ( convBase_TaWNegPC(timeModelSE,nodesModelSel,converter_techs,yearsSel,vintage) 
                    + convBase_TaWPosPC(timeModelSE,nodesModelSel,converter_techs,yearsSel,vintage) )
                    * ConvBase_technology(converter_techs,vintage,"TaWCostDueToPowerChange")
$ENDIF.useTaW
            )
    ;
    
Eq_convBase_operationalCosts_OMFix(yearsSel) ..
    convBase_operationalCosts_OMFix(yearsSel) 
    =e= 
    1000 * sum(convBase_usedTech( nodesModelSel, converter_techs,yearsSel,vintage ),
        convBase_totalCapacity(nodesModelSel,converter_techs,yearsSel,vintage)
        * ConvBase_technology(converter_techs,vintage,"Invest")
        * ConvBase_technology(converter_techs,vintage,"OMFix")
        * %numberOfDaysAnalyzed% / 365);


Eq_convBase_decommissioningCosts(yearsSel) ..
    convBase_decommissioningCosts(yearsSel)
    =e=
    1000 * sum(convBase_usedTech(nodesModelSel,converter_techs,yearsSel,vintage),
        convBase_unitsDecom(nodesModelSel,converter_techs,yearsSel,vintage)
            * ConvBase_technology(converter_techs,vintage,'UnitCapacity') / 1000
            * ConvBase_technology(converter_techs,vintage,"Decom"));
     

* *-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*
* Definition of model

Model M_ConventionalBase_Cost
/
  Eq_convBase_operationalCosts_OMVar
  Eq_convBase_operationalCosts_OMFix
  Eq_convBase_investmentCosts
  Eq_convBase_decommissioningCosts	
/;

Model M_ConventionalBase
/
  Eq_convBase_capacityBalance
  Eq_convBase_capacityDecom
  Eq_convBase_upperCapacityLimit
  Eq_convBase_lowerCapacityLimit
  Eq_convBase_firmCapacity
  
  Eq_convBase_generatorMaxGenLimit
  Eq_convBase_generatorMustRun   
  Eq_convBase_minimalFLH
  Eq_convBase_fuelConsumptionAnnualPerFuel
  
$IFTHEN "%convBase_useTaW%" == "1"
  Eq_convBase_TaWPosPC
  Eq_convBase_TaWNegPC
$ENDIF

  M_ConventionalBase_Cost
/;
