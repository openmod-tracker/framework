* ==== declaration storage unit decay states ====
set decay_states(*) /
$ondelim
$if exist %gams.scrDir%/set_decay_states.csv $include %gams.scrDir%/set_decay_states.csv
$offdelim
$if not exist %gams.scrDir%/set_decay_states.csv $log "No set elements for decay states included."
/;


* ==== declaration of variables ====

integer variables
  storage_unitsTotal_MIP(nodesModel,years,storage_techs,vintage
    ) "Total integer number of active storage units in the system"

alias(years, yearsCom);
positive variables
  storage_unitsBuild(nodesModel,years,storage_techs,vintage
    ) "Number of storage units built" 
  storage_unitsDecom(nodesModel,years,storage_techs,vintage
    ) "Number of storage units decommissioned"
  storage_unitsTotal(nodesModel,years,storage_techs,vintage
    ) "Total number of active storage units in the system"
    
  storage_level(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Storage level per unit and commodity"
  storage_charge(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Commodity charged into the system (Influx)"
    
  storage_selfdischarge(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Amount of stored commodities lost due to self discharge"
  storage_unitsRemaining(nodesModel,years,yearsCom,storage_techs,vintage
    ) "Units remaining from a particular year"
  storage_unitsPerDecayStateActive(nodesModel,years,storage_techs,vintage,decay_states
    ) "Number of active units having been used up to a certain number of cycles."
  storage_unitsPerDecayStateDecom(nodesModel,years,storage_techs,vintage,decay_states
    ) "Number of decommissioned units having been used up to a certain number of cycles."
  ;

* ==== collect input data from future interface modules ====
$onEmpty
$offListing
set pc_storage_reservoirParam 
    /
    unitsBuild          "Exogenous given units to be built in a given year", 
    unitsLowerLimit     "Lower limit on total units for all vintage classes", 
    unitsUpperLimit     "Upper limit on total number of units of all vintage classes", 
    unitsDelta          "Maximum allowed delta of units per year",
    optimize            "Allow additional investments"
    /;
table storage_reservoirParamIn(nodesData,years,storage_techs,pc_storage_reservoirParam)
$ondelim
$if exist %gams.scrDir%/storage_reservoirParam.csv $include %gams.scrDir%/storage_reservoirParam.csv
$offdelim
$if not exist %gams.scrDir%/storage_reservoirParam.csv $log "No bounds for storage units included"
;

parameter storage_reservoirParam(nodesModel,years,storage_techs,pc_storage_reservoirParam);
$batinclude %aggregateNodes% storage_reservoirParam(nodesModel,years,storage_techs,pc_storage_reservoirParam) storage_reservoirParamIn(nodesData,years,storage_techs,pc_storage_reservoirParam) sum
$batinclude %aggregateNodes% storage_reservoirParam(nodesModel,years,storage_techs,"optimize")                storage_reservoirParamIn(nodesData,years,storage_techs,"optimize")                smax


set pc_storage_techParam
    /
    lifeTime            "Technical lifetime of the unit for calculating decommissioning.",
    freeDecom           "Allow decommissioning of the unit before the end of the technical life time.",
    mipUnits            "Model the units of the technology as integer values.",
    levelLowerLimit     "Factor per unit for the lower limit of the storage level.",
    levelUpperLimit     "Factor per unit for the upper limit of the storage level.",
    capacityDecayYear   "Yearly reduction of upper limit due to storage unit decay.",
    useChargeDecay      "Indicate whether the storage unit has charge based decay states.",
    maxCRate            "Maximum charging rate in unit capacities per hour.",
    maxERate            "Maximum discharging rate in unit capacities per hour."
    /;
table storage_techParam(storage_techs,vintage,pc_storage_techParam)
$ondelim
$if exist %gams.scrDir%/storage_techParam.csv $include %gams.scrDir%/storage_techParam.csv
$offdelim
$if not exist %gams.scrDir%/storage_techParam.csv $log "No technology parameters for storage units included"
;

set pc_storage_sizeParam 
    / 
    size                "Coefficient for reservoir size per unit."
    selfdischarge       "Rate of self discharge per time step relative to the current state of charge."
    selfdischargeAbs    "Absolute rate of self discharge per time step."
    /;
table storage_sizeParam(storage_techs,vintage,commodity,pc_storage_sizeParam)
$ondelim
$if exist %gams.scrDir%/storage_sizeParam.csv $include %gams.scrDir%/storage_sizeParam.csv
$offdelim
$if not exist %gams.scrDir%/storage_sizeParam.csv $log "No reservoir capacities and losses for storage units included"
;

set pc_storage_decayParam 
    / 
    remainingCapacity   "Coefficient of remaining reservoir capacity per unit in given decay state."
    maxFullCycles       "maximum number of full charge cycles a unit can remain in the given state."
    /;
table storage_decayParam(storage_techs,vintage,decay_states,pc_storage_decayParam)
$ondelim
$if exist %gams.scrDir%/storage_decayParam.csv $include %gams.scrDir%/storage_decayParam.csv
$offdelim
$if not exist %gams.scrDir%/storage_decayParam.csv $log "No reservoir decay states included"
;

$onListing
$offEmpty

parameter representedYears(years);
representedYears(years) = years.val;
representedYears(years) = representedYears(years++1)-years.val;
representedYears(years) = max(representedYears(years), 1);
display representedYears;

* ==== calculation of mappings ====

* Map latest vintage to years for technologies with lifetime > 0
set storage_availTech(nodesModel,years,storage_techs,vintage);
storage_availTech(nodesModel,years,storage_techs,vintage)
    $(vintage.val = smax(vintage_a$(vintage_a.val <= years.val
        and storage_techParam(storage_techs,vintage_a,"lifeTime") > 0), vintage_a.val))
    = yes;

* Remove optimize=0 and unitsUpperLimit=0 from available technology map in modelled years
storage_availTech(nodesModel,years,storage_techs,vintage)
    $(yearsToCalc(years) 
        and (     storage_reservoirParam(nodesModel,years,storage_techs,"optimize") = 0
               or storage_reservoirParam(nodesModel,years,storage_techs,"unitsUpperLimit") = 0 ) )
    = no;
    
* Remove installed=0 from available technology map in non-modelled years
storage_availTech(nodesModel,years,storage_techs,vintage)
    $( ( not yearsToCalc(years))
        and storage_reservoirParam(nodesModel,years,storage_techs,"unitsBuild") = 0 )
    = no;
    

* Mapping for used technologies (available technologies during allowed lifetime)
set storage_usedTech(nodesModel,years,storage_techs,vintage);
storage_usedTech(nodesModel,yearsToCalc,storage_techs,vintage)
    $(vintage.val <= yearsToCalc.val
        and yearsToCalc.val <= smax(years$storage_availTech(nodesModel,years,storage_techs,vintage), 
                                            years.val + storage_techParam(storage_techs,vintage,"lifeTime"))
        ) = yes;

* Mapping for used commodities
set storage_usedCom(storage_techs,vintage,commodity);
option storage_usedCom < storage_sizeParam;

set storage_usedDecay(storage_techs,vintage,decay_states);
option storage_usedDecay < storage_decayParam;

set storage_usedTechCom(nodesModel,years,storage_techs,vintage,commodity);
storage_usedTechCom(nodesModel,years,storage_techs,vintage,commodity)
    $(storage_usedTech(nodesModel,years,storage_techs,vintage)
        and storage_usedCom(storage_techs,vintage,commodity)) 
    = yes;

* ==== parameter modifications ====
storage_reservoirParam(nodesModel,years,storage_techs,"unitsLowerLimit")
        $sum(vintage, storage_techParam(storage_techs,vintage,"mipUnits"))
    = floor(storage_reservoirParam(nodesModel,years,storage_techs,"unitsLowerLimit"));
storage_reservoirParam(nodesModel,years,storage_techs,"unitsUpperLimit")
        $sum(vintage, storage_techParam(storage_techs,vintage,"mipUnits"))
    = ceil(storage_reservoirParam(nodesModel,years,storage_techs,"unitsUpperLimit"));

scalar storage_enableMIP;
storage_enableMIP = sum(storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage)$storage_techParam(storage_techs,vintage,"mipUnits"), 1 );


* ==== definition of variables ====

* Initialise Variables for UnitBuild and UnitDecom (necessary for pathOpt fixing)
storage_unitsBuild.l(nodesModel,years,storage_techs,vintage) = 0;
storage_unitsBuild.l(nodesModel,years,storage_techs,vintage)
        $storage_availTech(nodesModel,years,storage_techs,vintage)
    = storage_reservoirParam(nodesModel,years,storage_techs,"unitsBuild");
storage_unitsBuild.l(nodesModel,years,storage_techs,vintage)
        $(storage_availTech(nodesModel,years,storage_techs,vintage)
            and storage_techParam(storage_techs,vintage,"mipUnits"))
    = floor(storage_reservoirParam(nodesModel,years,storage_techs,"unitsBuild"));
storage_unitsDecom.l(nodesModel,years,storage_techs,vintage) = 0;

storage_unitsTotal.up(nodesModel,years,storage_techs,vintage)
        $(storage_availTech(nodesModel,years,storage_techs,vintage)
            and storage_techParam(storage_techs,vintage,"mipUnits"))
    = storage_reservoirParam(nodesModel,years,storage_techs,"unitsUpperLimit");


* For PIPS-IPM we need to set a default upperBound on all variables to enable better convergence
$ifthene.upperBound %upperBound%<inf
$log Core_storage: Upper bound of %upperBound% active!

storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit")
    $( sum(vintage$storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage), 1 )
        and storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit") > %upperBound% )
    = %upperBound%;

storage_unitsBuild.up(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
    $( storage_availTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
        and storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit") >= 0
        and storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit") < inf)
    = storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit");
storage_unitsDecom.up(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
    $( storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
        and storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit") >= 0
        and storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit") < inf)
    = storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit");
storage_unitsTotal.up(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
    $( storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
        and storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit") >= 0
        and storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit") < inf)
    = storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit");
storage_level.up(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
    $( storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
        and storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit") >= 0
        and storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit") < inf)
    = storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,"unitsUpperLimit")
        * storage_techParam(storage_techs,vintage,"levelUpperLimit")
        * storage_sizeParam(storage_techs,vintage,commodity,"size");
$endif.upperBound



* ==== declaration of equations ====
    
equations
  Eq_storage_unitsBalance(nodesModel,years,storage_techs,vintage
    ) "Ensures the units balance over the planning period."
  Eq_storage_unitsFixedDecom(nodesModel,years,storage_techs,vintage
    ) "Restricts the fixed decommissioning of units over the planning period."
  Eq_storage_unitsFreeDecom(nodesModel,years,storage_techs,vintage
    ) "Restricts the free decommissioning of units over the planning period."
  Eq_storage_unitsUpperLimit(nodesModel,years,storage_techs
    ) "Upper bound for the total number of units."
  Eq_storage_unitsLowerLimit(nodesModel,years,storage_techs
    ) "Lower bound for the total number of units."
  Eq_storage_unitsTotalMIP(nodesModel,years,storage_techs,vintage
    ) "Fixes the total number of units to the corresponding integer variable."
    
  Eq_storage_levelUpperLimit(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Upper bound for the total number of units."
  Eq_storage_levelLowerLimit(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Lower bound for the total number of units."
  Eq_storage_selfdischarge(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Stored commodities lost due to self discharge."
  Eq_storage_remainingUnitsBalance(nodesModel,years,storage_techs,vintage
    ) "Currently available units must have been built at some point in time."
  Eq_storage_remainingUnitsUpperLimit(nodesModel,years,yearsCom,storage_techs,vintage
    ) "There cannot be more units from a certain year than the amount built in that year."
  Eq_storage_charge(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Positive change in state of charge is influx."
  Eq_storage_cRateLimit(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Limit charging rate based on unit capacity."
  Eq_storage_eRateLimit(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Limit discharging rate based on unit capacity."
    
  Eq_storage_chargeBasedDecayStates(nodesModel,years,storage_techs,vintage,commodity
    ) "Determine decay states of storage units."
  Eq_storage_chargeBasedDecayDecom(nodesModel,years,storage_techs,vintage
    ) "All decomminsioned units must have a decay state."
  Eq_storage_chargeBasedDecayActive(nodesModel,years,storage_techs,vintage
    ) "All active units must have a decay state."
  Eq_storage_chargeBasedDecayDecomStates(nodesModel,years,storage_techs,vintage,decay_states
    ) "Only unit decommission states which have actually been in use can be decommissioned."
  ;


* ==== equation definition ====

Eq_storage_unitsBalance(nodesModelSel,yearsSel,storage_techs,vintage)
    $storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage)
    ..
    storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage) 
    =e= 
     sum(years$(years.val <= yearsSel.val ), 
        (  storage_unitsBuild(nodesModelSel,years,storage_techs,vintage)
                $storage_availTech(nodesModelSel,years,storage_techs,vintage)
         - storage_unitsDecom(nodesModelSel,years,storage_techs,vintage)
                $storage_usedTech(nodesModelSel,years,storage_techs,vintage)
          ));

Eq_storage_unitsFixedDecom(nodesModelSel,yearsSel,storage_techs,vintage)
    $( storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage)
        AND NOT storage_techParam(storage_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - storage_techParam(storage_techs,vintage,'LifeTime')), 
        storage_unitsBuild(nodesModelSel,years,storage_techs,vintage)$storage_availTech(nodesModelSel,years,storage_techs,vintage)) 
    =e=
    sum(years$(years.val <= yearsSel.val), 
        storage_unitsDecom(nodesModelSel,years,storage_techs,vintage)$storage_usedTech(nodesModelSel,years,storage_techs,vintage));

Eq_storage_unitsFreeDecom(nodesModelSel,yearsSel,storage_techs,vintage)
    $( storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage)
        AND storage_techParam(storage_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - storage_techParam(storage_techs,vintage,'LifeTime')), 
        storage_unitsBuild(nodesModelSel,years,storage_techs,vintage)$storage_availTech(nodesModelSel,years,storage_techs,vintage)) 
    =l=
    sum(years$(years.val <= yearsSel.val), 
        storage_unitsDecom(nodesModelSel,years,storage_techs,vintage)$storage_usedTech(nodesModelSel,years,storage_techs,vintage));

Eq_storage_unitsLowerLimit(nodesModelSel,yearsSel,storage_techs)
    $(storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsLowerLimit') > 0)
    ..
    sum(vintage$storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage),
        storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage))
    =g= 
    storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,"unitsLowerLimit");
    
Eq_storage_unitsUpperLimit(nodesModelSel,yearsSel,storage_techs)
    $(storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit') >= 0)
    ..
    sum(vintage$storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage),
        storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage))
    =l= 
    storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,"unitsUpperLimit");

Eq_storage_unitsTotalMIP(nodesModelSel,yearsSel,storage_techs,vintage)
    $( storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage)
        AND storage_techParam(storage_techs,vintage,"mipUnits") = 1 )
    ..
    storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
    =e=
    storage_unitsTotal_MIP(nodesModelSel,yearsSel,storage_techs,vintage);


Eq_storage_levelLowerLimit(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity))
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =g=
    storage_techParam(storage_techs,vintage,"levelLowerLimit")
    * storage_sizeParam(storage_techs,vintage,commodity,"size")
    * storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage);

Eq_storage_levelUpperLimit(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity))
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =l=
    storage_techParam(storage_techs,vintage,"levelUpperLimit")
    * storage_sizeParam(storage_techs,vintage,commodity,"size")
    * (storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)$(storage_techParam(storage_techs,vintage,"capacityDecayYear") = 0)
     + sum(yearsCom$(yearsCom.val <= yearsSel.val),
           storage_unitsRemaining(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage)
           * (1 - (yearsSel.val - yearsCom.val) * storage_techParam(storage_techs,vintage,"capacityDecayYear"))
          )$(storage_techParam(storage_techs,vintage,"capacityDecayYear") > 0)
          - sum(decay_states$storage_usedDecay(storage_techs,vintage,decay_states),
                (1 - storage_decayParam(storage_techs,vintage,decay_states,"remainingCapacity"))
                * storage_unitsPerDecayStateActive(nodesModelSel,yearsSel,storage_techs,vintage,decay_states)
                )$storage_techParam(storage_techs,vintage,"useChargeDecay"));
      
Eq_storage_remainingUnitsBalance(nodesModelSel,yearsSel,storage_techs,vintage)
    $( storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage)
        AND storage_techParam(storage_techs,vintage,"capacityDecayYear") > 0 )
    ..
    storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
    =e=
    sum(years, storage_unitsRemaining(nodesModelSel,yearsSel,years,storage_techs,vintage));
    
Eq_storage_remainingUnitsUpperLimit(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage)
    $( storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage)
        AND storage_techParam(storage_techs,vintage,"capacityDecayYear") > 0 )
    ..
    storage_unitsRemaining(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage)
    =l=
    storage_unitsBuild(nodesModelSel,yearsCom,storage_techs,vintage)$(yearsCom.val <= yearsSel.val);

Eq_storage_selfdischarge(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    and ((storage_sizeParam(storage_techs,vintage,commodity,"selfdischarge") <> 0) or (storage_sizeParam(storage_techs,vintage,commodity,"selfdischargeAbs") <> 0)))
    ..
    storage_selfdischarge(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =e=
    storage_level(timeModelToCalc--1,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    * storage_sizeParam(storage_techs,vintage,commodity,"selfdischarge")
    + storage_sizeParam(storage_techs,vintage,commodity,"selfdischargeAbs");
    
Eq_storage_charge(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity))
    ..
    storage_charge(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =g=
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    - storage_level(timeModelToCalc--1,nodesModelSel,yearsSel,storage_techs,vintage,commodity);

Eq_storage_cRateLimit(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_techParam(storage_techs,vintage,"maxCRate") > 0)
    ..
    storage_charge(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =l=
    storage_techParam(storage_techs,vintage,"maxCRate")
    * storage_sizeParam(storage_techs,vintage,commodity,"size")
    * storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage);
    
Eq_storage_eRateLimit(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_techParam(storage_techs,vintage,"maxERate") > 0)
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    - storage_level(timeModelToCalc--1,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =g=
    - storage_techParam(storage_techs,vintage,"maxERate")
    * storage_sizeParam(storage_techs,vintage,commodity,"size")
    * storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage);

alias(yearsSel, yearS2);
Eq_storage_chargeBasedDecayStates(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
    sum(yearS2$(yearS2.val <= yearsSel.val), representedYears(yearS2)
       * sum(timeModel, storage_charge(timeModel,nodesModelSel,yearS2,storage_techs,vintage,commodity)))
    =l=
    storage_sizeParam(storage_techs,vintage,commodity,"size")
    * sum(decay_states$storage_usedDecay(storage_techs,vintage,decay_states), 
            storage_decayParam(storage_techs,vintage,decay_states,"maxFullCycles")
            * (storage_unitsPerDecayStateActive(nodesModelSel,yearsSel,storage_techs,vintage,decay_states)
                + sum(yearS2$(yearS2.val <= yearsSel.val), storage_unitsPerDecayStateDecom(nodesModelSel,yearS2,storage_techs,vintage,decay_states))));
                
Eq_storage_chargeBasedDecayDecom(nodesModelSel,yearsSel,storage_techs,vintage)
    $(storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
    storage_unitsDecom(nodesModelSel,yearsSel,storage_techs,vintage)
    =e=
    sum(decay_states$storage_usedDecay(storage_techs,vintage,decay_states),
        storage_unitsPerDecayStateDecom(nodesModelSel,yearsSel,storage_techs,vintage,decay_states));
        
Eq_storage_chargeBasedDecayActive(nodesModelSel,yearsSel,storage_techs,vintage)
    $(storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
    storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
    =e=
    sum(decay_states$storage_usedDecay(storage_techs,vintage,decay_states),
        storage_unitsPerDecayStateActive(nodesModelSel,yearsSel,storage_techs,vintage,decay_states));
        
Eq_storage_chargeBasedDecayDecomStates(nodesModelSel,yearsSel(years),storage_techs,vintage,decay_states)
    $(storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
    storage_unitsPerDecayStateDecom(nodesModelSel,years,storage_techs,vintage,decay_states)
    =l=
    storage_unitsPerDecayStateActive(nodesModelSel,years-1,storage_techs,vintage,decay_states)
    
* ==== model definition ====

Model M_core_storage
/
  Eq_storage_unitsBalance
  Eq_storage_unitsFixedDecom
  Eq_storage_unitsFreeDecom
  Eq_storage_unitsLowerLimit
  Eq_storage_unitsUpperLimit
  Eq_storage_unitsTotalMIP
  Eq_storage_levelLowerLimit
  Eq_storage_levelUpperLimit
  Eq_storage_selfdischarge
  Eq_storage_remainingUnitsBalance
  Eq_storage_remainingUnitsUpperLimit
  Eq_storage_charge
  Eq_storage_cRateLimit
  Eq_storage_eRateLimit
  Eq_storage_chargeBasedDecayStates
  Eq_storage_chargeBasedDecayDecom
  Eq_storage_chargeBasedDecayActive
  Eq_storage_chargeBasedDecayDecomStates
/;
