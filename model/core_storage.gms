* ==== declaration storage unit decay states ====
Set decay_states "storage unit states" / new "default state. Nominal operation at specification capacity without any degradation." /
$onmulti
$onempty
Set decay_states "user definded unit states" / 
$ondelim
$if exist %gams.scrDir%/set_decay_states.csv $include %gams.scrDir%/set_decay_states.csv
$offdelim
$if not exist %gams.scrDir%/set_decay_states.csv $log "No set elements for decay states included."
/;
$offempty
$offmulti

display decay_states;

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
	
  storage_unitsStateTracker(nodesModel,years,yearsCom,storage_techs,vintage,decay_states
    ) "Decay state tracking based on unit age and usage"
  storage_unitsStateTrackerDecom(nodesModel,years,yearsCom,storage_techs,vintage,decay_states
    ) "Number of decommissioned units having been used up to a certain number of cycles."
	
  storage_levelPerState(timeModel,nodesModel,years,yearsCom,storage_techs,vintage,commodity,decay_states
    ) "Storage level per unit of a certain decay_state, and commodity"
  storage_chargePerState(timeModel,nodesModel,years,yearsCom,storage_techs,vintage,commodity,decay_states
    ) "Commodity charged into the units of a certain decay state(Influx)"
    
  storage_selfdischarge(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Amount of stored commodities lost due to self discharge"
	
  storage_unitsHighSoC(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Units with a high state of charge."

binary variables
  storage_highSoCReached(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "State of charge surpasses given threshold."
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
    lifeTime                   "Technical lifetime of the unit for calculating decommissioning.",
    freeDecom                  "Allow decommissioning of the unit before the end of the technical life time.",
    mipUnits                   "Model the units of the technology as integer values.",
    levelLowerLimit            "Factor per unit for the lower limit of the storage level.",
    levelUpperLimit            "Factor per unit for the upper limit of the storage level.",
    capacityDecayYear          "Yearly reduction of upper limit due to storage unit decay.",
    useChargeDecay             "Indicate whether the storage unit has charge based decay states.",
    maxCRate                   "Maximum charging rate in unit capacities per hour.",
    maxERate                   "Maximum discharging rate in unit capacities per hour."
	cRateReduction             "C-rate reduction when units are at a high state of charge."
	cRateReductionThreshold    "State of charge at which the C-rate reduction is applied."
    /;
table storage_techParam(storage_techs,vintage,pc_storage_techParam)
$onDelim
$if exist %gams.scrDir%/storage_techParam.csv $include %gams.scrDir%/storage_techParam.csv
$offDelim
$if not exist %gams.scrDir%/storage_techParam.csv $log "No technology parameters for storage units included"
;

set pc_storage_sizeParam 
    / 
    size                "Coefficient for reservoir size per unit."
    selfdischarge       "Rate of self discharge per time step relative to the current state of charge."
    selfdischargeAbs    "Absolute rate of self discharge per time step."
    /;
table storage_sizeParam(storage_techs,vintage,commodity,pc_storage_sizeParam)
$onDelim
$if exist %gams.scrDir%/storage_sizeParam.csv $include %gams.scrDir%/storage_sizeParam.csv
$offDelim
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
* Set default new state parameters if no usable states are present
storage_decayParam(storage_techs,vintage,"new","remainingCapacity") = 1.0;
storage_decayParam(storage_techs,vintage,"new","maxFullCycles") = 0; 
storage_decayParam(storage_techs,vintage,"new","maxFullCycles")
    $(smax(decay_states, storage_decayParam(storage_techs,vintage,decay_states,"maxFullCycles")) = 0)
    = inf;
	
display storage_decayParam;

$onListing

parameter representedYears(years);
representedYears(years) = years.val;
representedYears(years) = representedYears(years++1)-years.val;
representedYears(years) = max(representedYears(years), 1);
display representedYears;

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
  Eq_storage_selfdischarge(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Stored commodities lost due to self discharge."
  Eq_storage_unitsBalanceStates(nodesModel,years,storage_techs,vintage
    ) "Currently available units must have been built at some point in time and have some state of degradation."
  Eq_storage_unitsUpperLimitPerState(nodesModel,years,yearsCom,storage_techs,vintage
    ) "There cannot be more units from a certain year than the amount built in that year."
  Eq_storage_cRateLimit(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Limit charging rate based on unit capacity."
  Eq_storage_eRateLimit(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Limit discharging rate based on unit capacity."

  Eq_storage_levelStateSum(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Sum of decay class storage levels is the global level."
  Eq_storage_levelUpperLimitPerState(timeModel,nodesModel,years,yearsCom,storage_techs,vintage,commodity,decay_states
    ) "Upper bound for units of a certain state."
  Eq_storage_chargingPerState(timeModel,nodesModel,years,yearsCom,storage_techs,vintage,commodity,decay_states
    ) "Positive change in state of charge is influx for each decay class."
  Eq_storage_chargeBasedDecayDistribution(nodesModel,years,yearsCom,storage_techs,vintage,commodity,decay_states
    ) "Determine decay states of storage units."
  Eq_storage_unitsDecomStateSum(nodesModel,years,storage_techs,vintage
    ) "All decomminsioned units must have a decay state."

  Eq_storage_highSoC(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Test if high state of charge is reached."
  Eq_storage_unitsHighSoC(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Set units with high SoC to number of total units."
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
        and storage_techParam(storage_techs,vintage,"levelLowerLimit") > 0)
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =g=
    storage_techParam(storage_techs,vintage,"levelLowerLimit")
    * storage_sizeParam(storage_techs,vintage,commodity,"size")
    * storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage);

Eq_storage_levelUpperLimit(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
        and storage_techParam(storage_techs,vintage,"levelUpperLimit") >= 0)
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =l=
    storage_techParam(storage_techs,vintage,"levelUpperLimit")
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
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    and ((storage_sizeParam(storage_techs,vintage,commodity,"selfdischarge") <> 0)
         or (storage_sizeParam(storage_techs,vintage,commodity,"selfdischargeAbs") <> 0)))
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
    * storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
	- (storage_techParam(storage_techs,vintage,"cRateReduction")
	* storage_sizeParam(storage_techs,vintage,commodity,"size")
	* storage_unitsHighSoC(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity))$(storage_techParam(storage_techs,vintage,"cRateReductionThreshold") > 0);
    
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
	
Eq_storage_highSoC(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_techParam(storage_techs,vintage,"cRateReductionThreshold") > 0)
    ..
    storage_highSoCReached(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
	* inf
    =g=
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
	- (storage_techParam(storage_techs,vintage,"cRateReductionThreshold")
	* storage_sizeParam(storage_techs,vintage,commodity,"size")
	* storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage));
	
Eq_storage_unitsHighSoC(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_techParam(storage_techs,vintage,"cRateReductionThreshold") > 0)
    ..
    storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
    - storage_unitsHighSoC(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =l=
    (1 - storage_highSoCReached(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)) * inf;
	
Eq_storage_levelStateSum(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =e=
    sum((yearsCom,decay_states)$storage_usedDecay(storage_techs,vintage,decay_states),
        storage_levelPerState(timeModelSel,nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity,decay_states));
    
Eq_storage_levelUpperLimitPerState(timeModelSel,nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity,decay_states)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
    storage_levelPerState(timeModelSel,nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity,decay_states)
    =l=
    storage_techParam(storage_techs,vintage,"levelUpperLimit")
    * storage_sizeParam(storage_techs,vintage,commodity,"size")
	* (storage_decayParam(storage_techs,vintage,decay_states,"remainingCapacity")
       - (yearsSel.val - yearsCom.val) * storage_techParam(storage_techs,vintage,"capacityDecayYear"))
	* storage_unitsStateTracker(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states);
    
alias(decay_states, dc_states);
alias(years, prev_years);
Eq_storage_chargeBasedDecayDistribution(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity,decay_states)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
	sum(prev_years$(prev_years.val < yearsSel.val), representedYears(prev_years)
		* (sum(dc_states$(storage_usedDecay(storage_techs,vintage,dc_states)
					   and storage_decayParam(storage_techs,vintage,dc_states,"maxFullCycles")
						   >= storage_decayParam(storage_techs,vintage,decay_states,"maxFullCycles")),
			sum(timeModel, storage_chargePerState(timeModel,nodesModelSel,prev_years,yearsCom,storage_techs,vintage,commodity,dc_states)))))
    =l=
    storage_sizeParam(storage_techs,vintage,commodity,"size")
    * sum(dc_states$(storage_usedDecay(storage_techs,vintage,dc_states)
                   and storage_decayParam(storage_techs,vintage,dc_states,"maxFullCycles")
                       >= storage_decayParam(storage_techs,vintage,decay_states,"maxFullCycles")),
        storage_decayParam(storage_techs,vintage,dc_states,"maxFullCycles")
        * (storage_unitsStateTracker(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,dc_states)
		   + sum(prev_years$(prev_years.val <= yearsSel.val), storage_unitsStateTrackerDecom(nodesModelSel,prev_years,yearsCom,storage_techs,vintage,dc_states))));

Eq_storage_chargingPerState(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity,decay_states)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
      and storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
    storage_chargePerState(timeModelSel,nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity,decay_states)
    =g=
    storage_levelPerState(timeModelToCalc,nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity,decay_states)
    - storage_levelPerState(timeModelToCalc--1,nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,commodity,decay_states);

Eq_storage_unitsDecomStateSum(nodesModelSel,yearsSel,storage_techs,vintage)
    $(storage_techParam(storage_techs,vintage,"useChargeDecay"))
    ..
    storage_unitsDecom(nodesModelSel,yearsSel,storage_techs,vintage)
    =e=
    sum((yearsCom,decay_states)$storage_usedDecay(storage_techs,vintage,decay_states),
        storage_unitsStateTrackerDecom(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states));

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
  Eq_storage_selfdischarge
  Eq_storage_unitsBalanceStates
  Eq_storage_unitsUpperLimitPerState
  Eq_storage_cRateLimit
  Eq_storage_eRateLimit
  Eq_storage_levelStateSum
  Eq_storage_levelUpperLimitPerState
  Eq_storage_chargeBasedDecayDistribution
  Eq_storage_chargingPerState
  Eq_storage_unitsDecomStateSum
  Eq_storage_highSoC
  Eq_storage_unitsHighSoC
/;
