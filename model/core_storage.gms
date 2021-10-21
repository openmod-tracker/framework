
* ==== declaration of variables ====

integer variables
  storage_unitsTotal_MIP(nodesModel,years,storage_techs,vintage
    ) "Total integer number of active storage units in the system"

positive variables
  storage_unitsBuild(nodesModel,years,storage_techs,vintage
    ) "Number of storage units built" 
  storage_unitsDecom(nodesModel,years,storage_techs,vintage
    ) "Number of storage units decommissioned"
  storage_unitsTotal(nodesModel,years,storage_techs,vintage
    ) "Total number of active storage units in the system"
    
  storage_level(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Storage level per unit and commodity"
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
$onDelim
$if exist %gams.scrDir%/storage_reservoirParam.csv $include %gams.scrDir%/storage_reservoirParam.csv
$offDelim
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
    levelUpperLimit     "Factor per unit for the upper limit of the storage level."
    /;
table storage_techParam(storage_techs,vintage,pc_storage_techParam)
$onDelim
$if exist %gams.scrDir%/storage_techParam.csv $include %gams.scrDir%/storage_techParam.csv
$offDelim
$if not exist %gams.scrDir%/storage_techParam.csv $log "No technology parameters for storage units included"
;

set pc_storage_sizeParam 
    / 
    size                "Coefficent for reservoir size per unit."
    selfdischarge       "Rate of self discharge per time step."
    /;
table storage_sizeParam(storage_techs,vintage,commodity,pc_storage_sizeParam)
$onDelim
$if exist %gams.scrDir%/storage_sizeParam.csv $include %gams.scrDir%/storage_sizeParam.csv
$offDelim
$if not exist %gams.scrDir%/storage_sizeParam.csv $log "No reservoir capacities and losses for storage units included"
;

$onListing
$offEmpty
* ==== aggregation of time series ====
* derive upper and lower profiles then aggregate
set storage_level_hasProfileIn(nodesData,storage_techs,vintage,pc_storage_levelProfile);
option storage_level_hasProfileIn < storage_levelProfileIn;

set storage_level_hasProfile(nodesModel,storage_techs,vintage,pc_storage_levelProfile);
storage_level_hasProfile(nodesModelToCalc,storage_techs,vintage,pc_storage_levelProfile)
    = sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc),
            storage_level_hasProfileIn(nodesData,storage_techs,vintage,pc_storage_levelProfile));

* ==== calculation of mappings ====

* Technologies with a lifeTime > 0 are available
set storage_availTech(nodesModel,years,storage_techs,vintage);
storage_availTech(nodesModel,years,storage_techs,vintage)
    $(vintage.val = smax(vintage_a$(vintage_a.val <= years.val
        and storage_techParam(storage_techs,vintage_a,"lifeTime") > 0), vintage_a.val))
    = yes;

* Technologies to optimize become unavailable if they have an unitsUpperLimit of 0
storage_availTech(nodesModel,years,storage_techs,vintage)
    $(yearsToCalc(years) and storage_reservoirParam(nodesModel,years,storage_techs,"unitsUpperLimit") = 0 )
    = no;

* Technologies already built become unavailable if they have an unitsBuild of 0
storage_availTech(nodesModel,years,storage_techs,vintage)
    $( ( not yearsToCalc(years)) and storage_reservoirParam(nodesModel,years,storage_techs,"unitsBuild") = 0 )
    = no;

* Used technologies are available technologies over their technical lifeTime
set storage_usedTech(nodesModel,years,storage_techs,vintage);
storage_usedTech(nodesModel,yearsToCalc,storage_techs,vintage)
    $(vintage.val <= yearsToCalc.val
        and yearsToCalc.val <= smax(years$storage_availTech(nodesModel,years,storage_techs,vintage), 
                                            years.val + storage_techParam(storage_techs,vintage,"lifeTime"))
        ) = yes;


* Mapping for used commodities
set storage_usedCom(storage_techs,vintage,commodity);
option storage_usedCom < storage_sizeParam;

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
  Eq_storage_unitsFixedLimit(nodesModel,years,storage_techs
    ) "Fixed bound for the total number of units."
  Eq_storage_unitsTotalMIP(nodesModel,years,storage_techs,vintage
    ) "Fixes the total number of units to the corresponding integer variable."
    
  Eq_storage_levelUpperLimit(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Upper bound for the total number of units."
  Eq_storage_levelLowerLimit(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Lower bound for the total number of units."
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
        and not storage_techParam(storage_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - storage_techParam(storage_techs,vintage,'LifeTime')), 
        storage_unitsBuild(nodesModelSel,years,storage_techs,vintage)$storage_availTech(nodesModelSel,years,storage_techs,vintage)) 
    =e=
    sum(years$(years.val <= yearsSel.val), 
        storage_unitsDecom(nodesModelSel,years,storage_techs,vintage)$storage_usedTech(nodesModelSel,years,storage_techs,vintage));

Eq_storage_unitsFreeDecom(nodesModelSel,yearsSel,storage_techs,vintage)
    $( storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage)
        and storage_techParam(storage_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - storage_techParam(storage_techs,vintage,'LifeTime')), 
        storage_unitsBuild(nodesModelSel,years,storage_techs,vintage)$storage_availTech(nodesModelSel,years,storage_techs,vintage)) 
    =l=
    sum(years$(years.val <= yearsSel.val), 
        storage_unitsDecom(nodesModelSel,years,storage_techs,vintage)$storage_usedTech(nodesModelSel,years,storage_techs,vintage));

Eq_storage_unitsLowerLimit(nodesModelSel,yearsSel,storage_techs)
    $(storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsLowerLimit') > 0
        and storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsLowerLimit')
            <> storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit') )
    ..
    sum(vintage$storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage),
        storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage))
    =g= 
    storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,"unitsLowerLimit");
    
Eq_storage_unitsUpperLimit(nodesModelSel,yearsSel,storage_techs)
    $(storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit') >= 0
        and storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit') < +INF
        and storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit')
            <> storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsLowerLimit') )
    ..
    sum(vintage$storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage),
        storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage))
    =l= 
    storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,"unitsUpperLimit");

Eq_storage_unitsFixedLimit(nodesModelSel,yearsSel,storage_techs)
    $(storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsLowerLimit') 
        = storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit') )
    ..
    sum(vintage$storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage),
        storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage))
    =e= 
    storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,"unitsUpperLimit");


Eq_storage_unitsTotalMIP(nodesModelSel,yearsSel,storage_techs,vintage)
    $( storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage)
        and storage_techParam(storage_techs,vintage,"mipUnits") = 1 )
    ..
    storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
    =e=
    storage_unitsTotal_MIP(nodesModelSel,yearsSel,storage_techs,vintage);


Eq_storage_levelLowerLimit(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
        and storage_levelProfile(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,"lower") > 0)
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =g=
	storage_levelProfile(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,"lower")
    * storage_sizeParam(storage_techs,vintage,commodity,"size")
    * storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage);

Eq_storage_levelUpperLimit(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
        and storage_levelProfile(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,"upper") >= 0)
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =l=
    storage_levelProfile(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,"upper")
    * storage_sizeParam(storage_techs,vintage,commodity,"size")
	* sum((decay_states,yearsCom), (storage_decayParam(storage_techs,vintage,decay_states,"remainingCapacity")
                                    - (yearsSel.val - yearsCom.val) * storage_techParam(storage_techs,vintage,"capacityDecayYear"))
									* storage_unitsStateTracker(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states));

Eq_storage_unitsBalanceStates(nodesModelSel,yearsSel,storage_techs,vintage)
    $( storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage))
    ..
    storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
    =e=
    sum((yearsCom,decay_states)$storage_usedDecay(storage_techs,vintage,decay_states), storage_unitsStateTracker(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states));
    
Eq_storage_unitsUpperLimitPerState(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage)
    $( storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage))
    ..
	sum(decay_states$storage_usedDecay(storage_techs,vintage,decay_states), storage_unitsStateTracker(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states)
	        + sum(years$(yearsCom.val <= yearsSel.val), storage_unitsStateTrackerDecom(nodesModelSel,years,yearsCom,storage_techs,vintage,decay_states)))
    =e=
    storage_unitsBuild(nodesModelSel,yearsCom,storage_techs,vintage)$(yearsCom.val <= yearsSel.val);

Eq_storage_selfdischarge(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    ..
    storage_selfdischarge(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =e=
    - storage_level(timeModelToCalc--1,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    * storage_sizeParam(storage_techs,vintage,commodity,"selfdischarge")
    + storage_sizeParam(storage_techs,vintage,commodity,"selfdischargeAbs");
    
Eq_storage_cRateLimit(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_techParam(storage_techs,vintage,"maxCRate") > 0)
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    - storage_level(timeModelToCalc--1,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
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
	
Eq_storage_levelStateSum(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =e=
    sum(yearsCom, storage_levelPerAge(timeModelSel,nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity));
    
Eq_storage_levelUpperLimitPerAge(timeModelSel,nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
    storage_levelPerAge(timeModelSel,nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity)
    =l=
    storage_techParam(storage_techs,vintage,"levelUpperLimit")
    * storage_sizeParam(storage_techs,vintage,commodity,"size")
	* sum(decay_states, (storage_decayParam(storage_techs,vintage,decay_states,"remainingCapacity")
                                    - (yearsSel.val - yearsCom.val) * storage_techParam(storage_techs,vintage,"capacityDecayYear"))
									* storage_unitsStateTracker(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states));
    
alias(decay_states, dc_states);
alias(years, prev_years);
Eq_storage_chargeBasedDecayDistribution(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
	sum(prev_years$(prev_years.val < yearsSel.val), representedYears(prev_years)
		* sum(timeModel, storage_chargePerAge(timeModel,nodesModelSel,prev_years,yearsCom,storage_techs,vintage,commodity)))
    =l=
    storage_sizeParam(storage_techs,vintage,commodity,"size")
    * sum(dc_states$storage_usedDecay(storage_techs,vintage,dc_states),
        storage_decayParam(storage_techs,vintage,dc_states,"maxFullCycles")
        * (storage_unitsStateTracker(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,dc_states)
		   + sum(prev_years$(prev_years.val <= yearsSel.val), storage_unitsStateTrackerDecom(nodesModelSel,prev_years,yearsCom,storage_techs,vintage,dc_states))));

Eq_storage_chargingPerAge(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
    storage_chargePerAge(timeModelSel,nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity)
    =g=
    storage_levelPerAge(timeModelToCalc,nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity)
    - storage_levelPerAge(timeModelToCalc--1,nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity);

Eq_storage_unitsDecomStateSum(nodesModelSel,yearsSel,storage_techs,vintage)
    $(storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
    storage_unitsDecom(nodesModelSel,yearsSel,storage_techs,vintage)
    =e=
    sum((yearsCom,decay_states)$storage_usedDecay(storage_techs,vintage,decay_states),
        storage_unitsStateTrackerDecom(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states));

alias(soc_states, soc_states_a, soc_states_b);
Eq_storage_unitsSoC_SOS1(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,soc_states)
    $(storage_validSoCRange(storage_techs,vintage) and storage_techParam(storage_techs,vintage,"sequentialSoC"))
    ..
    sum(soc_states_a$((storage_SoCParam(storage_techs,vintage,soc_states_a,"SoC") = storage_SoCParam(storage_techs,vintage,soc_states,"SoC")
                      or storage_SoCParam(storage_techs,vintage,soc_states_a,"SoC")
                                       = smax(soc_states_b$(storage_SoCParam(storage_techs,vintage,soc_states_b,"SoC") < storage_SoCParam(storage_techs,vintage,soc_states,"SoC")
                                                            and storage_usedTechSoCState(storage_techs,vintage,soc_states_b)),
                                                            storage_SoCParam(storage_techs,vintage,soc_states_b,"SoC")))
                      and storage_usedTechSoCState(storage_techs,vintage,soc_states_a)),
        storage_SoCRange_active(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states_a))
    * storage_bigM(storage_techs,vintage)
    =g=
    storage_unitsSoC(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states);
    
Eq_storage_unitsSoC_range_sum_SOS1(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage)
    $(storage_validSoCRange(storage_techs,vintage) and storage_techParam(storage_techs,vintage,"sequentialSoC"))
    ..
    sum(soc_states$storage_usedTechSoCState(storage_techs,vintage,soc_states), storage_SoCRange_active(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states)) =e= 1;
    
Eq_storage_unitsSoC_sum(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage)
    $storage_validSoCRange(storage_techs,vintage)
    ..
    storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
    =e=
    sum(soc_states$storage_usedTechSoCState(storage_techs,vintage,soc_states), storage_unitsSoC(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states));
    
Eq_storage_levelSoC(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_validSoCRange(storage_techs,vintage) and storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity))
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =e=
    storage_sizeParam(storage_techs,vintage,commodity,"size")
    * sum(soc_states$storage_usedTechSoCState(storage_techs,vintage,soc_states), storage_unitsSoC(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states)
                                                                               * storage_SoCParam(storage_techs,vintage,soc_states,"SoC"));

Eq_storage_cRateLimit_SoC(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_validSoCRange(storage_techs,vintage))
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    - storage_level(timeModelToCalc--1,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =l=
    storage_sizeParam(storage_techs,vintage,commodity,"size")
    * sum(soc_states$storage_usedTechSoCState(storage_techs,vintage,soc_states),
                    storage_SoCParam(storage_techs,vintage,soc_states,"cRate")
                    * storage_unitsSoC(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states));

Eq_storage_eRateLimit_SoC(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_validSoCRange(storage_techs,vintage))
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    - storage_level(timeModelToCalc--1,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =g=
    - storage_sizeParam(storage_techs,vintage,commodity,"size")
    * sum(soc_states$storage_usedTechSoCState(storage_techs,vintage,soc_states),
                    storage_SoCParam(storage_techs,vintage,soc_states,"eRate")
                    * storage_unitsSoC(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states));

* ==== model definition ====

Model M_core_storage
/
  Eq_storage_unitsBalance
  Eq_storage_unitsFixedDecom
  Eq_storage_unitsFreeDecom
  Eq_storage_unitsLowerLimit
  Eq_storage_unitsUpperLimit
  Eq_storage_unitsFixedLimit
  Eq_storage_unitsTotalMIP
  Eq_storage_levelLowerLimit
  Eq_storage_levelUpperLimit
/;
