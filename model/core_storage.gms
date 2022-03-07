* ==== declaration storage unit decay states ====
Set decay_states "storage degradation unit states" / new "Default state. Nominal operation at specification capacity without any degradation." /
$onmulti
$onempty
Set decay_states "user definded unit states" / 
$ondelim
$if exist %gams.scrDir%/set_decay_states.csv $include %gams.scrDir%/set_decay_states.csv
$offdelim
$if not exist %gams.scrDir%/set_decay_states.csv $log "No set elements for storage degradation states included."
/;
$offempty
$offmulti

display decay_states;

* === declaration of storage unit state of charge
Alias(soc_statesIn, *);
set pc_storage_SoCParam 
    / 
    SoC             "Nominal SoC of this state."
    cRate           "Maximum charge rate at current SoC."
    eRate           "Maximum discharge rate at current SoC."
    selfdischarge   "selfdischarge rate at current SoC."
    /;
$onempty
table storage_socparam(storage_techs,vintage,soc_statesIn,pc_storage_SoCParam)
$ondelim
$if exist %gams.scrDir%/storage_socparam.csv $include %gams.scrDir%/storage_socparam.csv
$offdelim
$if not exist %gams.scrDir%/storage_socparam.csv $log "No reservoir state of charge dependent information included"
;

set soc_states(soc_statesIn);
soc_states(soc_statesIn)$(smax((storage_techs,vintage), storage_SoCParam(storage_techs,vintage,soc_statesIn,"cRate")) > 0
                          or smax((storage_techs,vintage), storage_SoCParam(storage_techs,vintage,soc_statesIn,"eRate")) > 0) = yes;
$offempty

set ordered_socs / soc1*soc20 /;

display storage_SoCParam;
display soc_states;
display ordered_socs;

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
    
  storage_levelPerAge(timeModel,nodesModel,years,yearsCom,storage_techs,vintage,commodity
    ) "Storage level per unit of a certain decay_state, and commodity"
  storage_chargePerAge(timeModel,nodesModel,years,yearsCom,storage_techs,vintage,commodity
    ) "Commodity charged into the units of a certain decay state(Influx)"
    
  storage_losses(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Amount of stored commodities lost due to self discharge"
    
  storage_unitsSoC(timeModel,nodesModel,years,storage_techs,vintage,soc_statesIn
    ) "Units at certain SoC."

SOS1 variables 
  storage_unitsSoC_activeRange(timeModel,nodesModel,years,storage_techs,vintage,soc_statesIn
    ) "Allow SoCs in specific range to be used."
  storage_unitsStateTracker_activeRange(nodesModel,years,yearsCom,storage_techs,vintage,decay_states
    ) "Allow only one range of decay states per age group and year to enforce sequential decay state usage."
    
binary variable
  storage_unitsSoC_active(timeModel,nodesModel,years,storage_techs,vintage,soc_statesIn
    ) "Allow SoCs to be used."
;

* ==== collect input data from future interface modules ====
$onEmpty
$offListing
set pc_storage_reservoirParam 
    /
    unitsBuild          "Exogenously given units to be built in a given year", 
    unitsLowerLimit     "Lower limit on total units for all vintage classes", 
    unitsUpperLimit     "Upper limit on total number of units of all vintage classes", 
    unitsDelta          "Maximum allowed delta of units per year",
    noExpansion         "Prevent expansion beyond exogenous capacity expansion."
    /;
table storage_reservoirParamIn(nodesData,years,storage_techs,pc_storage_reservoirParam)
$onDelim
$if exist %gams.scrDir%/storage_reservoirparam.csv $include %gams.scrDir%/storage_reservoirparam.csv
$offDelim
$if not exist %gams.scrDir%/storage_reservoirparam.csv $log "No bounds for storage units included"
;

parameter storage_reservoirParam(nodesModel,years,storage_techs,pc_storage_reservoirParam);
$batinclude %aggregateNodes% storage_reservoirParam(nodesModel,years,storage_techs,pc_storage_reservoirParam) storage_reservoirParamIn(nodesData,years,storage_techs,pc_storage_reservoirParam) sum
$batinclude %aggregateNodes% storage_reservoirParam(nodesModel,years,storage_techs,"noExpansion")            storage_reservoirParamIn(nodesData,years,storage_techs,"noExpansion")            smin


set pc_storage_techParam
    /
    lifeTime                   "Technical lifetime of the unit for calculating decommissioning.",
    freeDecom                  "Allow decommissioning of the unit before the end of the technical life time.",
    mipUnits                   "Model the units of the technology as integer values.",
    levelLowerLimit            "Factor per unit for the lower limit of the storage level.",
    levelUpperLimit            "Factor per unit for the upper limit of the storage level.",
    capacityDecayYear          "Yearly reduction of upper limit due to storage unit decay.",
    useChargeDecay             "Indicate whether the storage unit has charge based decay states.",
    sequentialDecay            "The unit states of decay have to be used in sequential order and can only involve two neighboring states of decay at any time",
    sequentialSoC              "The unit states of charge have to be used in sequential order and can only involve two neighboring SoC at any time",
    maxCRate                   "Maximum charging rate in unit capacities per hour.",
    maxERate                   "Maximum discharging rate in unit capacities per hour."
    /;
table storage_techParam(storage_techs,vintage,pc_storage_techParam)
$onDelim
$if exist %gams.scrDir%/storage_techparam.csv $include %gams.scrDir%/storage_techparam.csv
$offDelim
$if not exist %gams.scrDir%/storage_techparam.csv $log "No technology parameters for storage units included"
;

set pc_storage_sizeParam 
    / 
    size                "Coefficient for reservoir size per unit."
    selfdischarge       "Rate of self discharge per time step relative to the current state of charge."
    selfdischargeAbs    "Absolute rate of self discharge per time step."
    /;
table storage_sizeParam(storage_techs,vintage,commodity,pc_storage_sizeParam)
$onDelim
$if exist %gams.scrDir%/storage_sizeparam.csv $include %gams.scrDir%/storage_sizeparam.csv
$offDelim
$if not exist %gams.scrDir%/storage_sizeparam.csv $log "No reservoir capacities and losses for storage units included"
;

set pc_storage_decayParam 
    / 
    remainingCapacity   "Coefficient of remaining reservoir capacity per unit in given decay state."
    maxFullCycles       "maximum number of full charge cycles a unit can remain in the given state."
    /;
table storage_decayParam(storage_techs,vintage,decay_states,pc_storage_decayParam)
$ondelim
$if exist %gams.scrDir%/storage_decayparam.csv $include %gams.scrDir%/storage_decayparam.csv
$offdelim
$if not exist %gams.scrDir%/storage_decayparam.csv $log "No reservoir decay states included"
;
* Set default new state parameters if no usable states are present
storage_decayParam(storage_techs,vintage,"new","remainingCapacity") = 1.0;
storage_decayParam(storage_techs,vintage,"new","maxFullCycles") = 0; 
storage_decayParam(storage_techs,vintage,"new","maxFullCycles")
    $(smax(decay_states, storage_decayParam(storage_techs,vintage,decay_states,"maxFullCycles")) = 0)
    = inf;
    
display storage_decayParam;

* SoC mappings
set storage_usedTechSoCState(storage_techs,vintage,soc_statesIn);
storage_usedTechSoCState(storage_techs,vintage,soc_states(soc_statesIn))
    $(storage_SoCParam(storage_techs,vintage,soc_states,"eRate") > 0
      and storage_SoCParam(storage_techs,vintage,soc_states,"cRate") > 0) 
    = yes;
    
display storage_usedTechSoCState;

set storage_validSoCRange(storage_techs,vintage);
storage_validSoCRange(storage_techs,vintage)
    = smax(soc_states$storage_usedTechSoCState(storage_techs,vintage,soc_states), storage_SoCParam(storage_techs,vintage,soc_states,"SoC")) = 1
      and smin(soc_states$storage_usedTechSoCState(storage_techs,vintage,soc_states), storage_SoCParam(storage_techs,vintage,soc_states,"SoC")) = 0;

display storage_validSoCRange;

* === Translate SoC parameters to ordered SoC-set ===
alias(soc_states, soc_states_c);
parameter storage_SoCParam_ordered(storage_techs,vintage,ordered_socs,pc_storage_SoCParam);
storage_SoCParam_ordered(storage_techs,vintage,ordered_socs,pc_storage_SoCParam)
    $storage_validSoCRange(storage_techs,vintage)
    = sum(soc_states$(ord(ordered_socs) = sum(soc_states_c$(storage_SoCParam(storage_techs,vintage,soc_states_c,"SoC") <= storage_SoCParam(storage_techs,vintage,soc_states,"SoC")
                                                           and storage_usedTechSoCState(storage_techs,vintage,soc_states_c)), 1)
                      and storage_usedTechSoCState(storage_techs,vintage,soc_states)),
          storage_SoCParam(storage_techs,vintage,soc_states,pc_storage_SoCParam));
display storage_SoCParam_ordered;

set storage_usedTechSoCStateOrdered(storage_techs,vintage,ordered_socs);
storage_usedTechSoCStateOrdered(storage_techs,vintage,ordered_socs)
    $(storage_SoCParam_ordered(storage_techs,vintage,ordered_socs,"eRate") > 0
      and storage_SoCParam_ordered(storage_techs,vintage,ordered_socs,"cRate") > 0) 
    = yes;
display storage_usedTechSoCStateOrdered;


parameter storage_bigM(storage_techs,vintage);
storage_bigM(storage_techs,vintage) = smax((nodesModel,years), storage_reservoirParam(nodesModel,years,storage_techs,"unitsUpperLimit"));
storage_bigM(storage_techs,vintage)$(storage_bigM(storage_techs,vintage) = INF) = 10000;
storage_bigM(storage_techs,vintage)$(storage_bigM(storage_techs,vintage) = 0) = 10000;

display storage_bigM;

set pc_storage_levelProfile
    /
    lower               "Lower profile for storage level"
    upper               "Upper profile for storage level"
    fixed               "Fixed profile for storage level"
    /;
table storage_levelProfileLoad(nodesData,storage_techs,vintage,pc_storage_levelProfile,timeModel)
$onDelim
$if exist %gams.scrDir%/storage_levelprofile.csv $include %gams.scrDir%/storage_levelprofile.csv
$offDelim
$if not exist %gams.scrDir%/storage_levelprofile.csv $log "No time series for storage level limits included."
;
parameter storage_levelProfileIn(timeModel,nodesData,storage_techs,vintage,pc_storage_levelProfile);
option storage_levelProfileIn < storage_levelProfileLoad;


* === calculate the number of years represented by single year to calc ===
$onListing
alias(yearsToCalc, yearsToCalc_a)
parameter representedYears(years);
representedYears(years) = years.val;
representedYears(years) = smin(yearsToCalc$(yearsToCalc.val > years.val or yearsToCalc.val = smax(yearsToCalc_a, yearsToCalc_a.val)), representedYears(yearsToCalc))-years.val;
representedYears(years) = max(representedYears(years), 1);
display yearsToCalc;
display representedYears;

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
storage_usedTech(nodesModel,years,storage_techs,vintage)
    $(vintage.val <= years.val
        and years.val < smax(years_a$storage_availTech(nodesModel,years_a,storage_techs,vintage), 
                                            years_a.val + storage_techParam(storage_techs,vintage,"lifeTime"))
        ) = yes;

* weighted average for a real sum of units upper limits, plain average if one region has an upper limit of inf
parameter storage_levelProfile(timeModel,nodesModel,years,storage_techs,vintage,pc_storage_levelProfile);
storage_levelProfile(timeModelToCalc,storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage),"upper")
    = storage_techParam(storage_techs,vintage,"levelUpperLimit");
storage_levelProfile(timeModelToCalc,storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage),"lower")
    = storage_techParam(storage_techs,vintage,"levelLowerLimit");

set storage_finiteUnitLimit(nodesModelToCalc,yearsToCalc,storage_techs);
storage_finiteUnitLimit(nodesModelToCalc,yearsToCalc,storage_techs) = sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit")) > 0
                                                 and sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit")) < inf;

storage_levelProfile(timeModelToCalc,storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage),pc_storage_levelProfile)
    $( storage_level_hasProfile(nodesModelToCalc,storage_techs,vintage,pc_storage_levelProfile)
        and storage_finiteUnitLimit(nodesModelToCalc,yearsToCalc,storage_techs)) 
    = round(
    sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc),
            storage_levelProfileIn(timeModelToCalc,nodesData,storage_techs,vintage,pc_storage_levelProfile)
            * storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit") )
    / sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc),
            storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit"))
    , 6 );    

storage_levelProfile(timeModelToCalc,storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage),pc_storage_levelProfile)
    $( storage_level_hasProfile(nodesModelToCalc,storage_techs,vintage,pc_storage_levelProfile)
        and sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc),
                    storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit")) = inf )
    = round(
    sum(nodesData$(aggregateNodesModel(nodesData,nodesModelToCalc)
                    and storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit") = inf ),
            storage_levelProfileIn(timeModelToCalc,nodesData,storage_techs,vintage,pc_storage_levelProfile))
    / sum(nodesData$(aggregateNodesModel(nodesData,nodesModelToCalc)
                    and storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit") = inf ),
            1)
    , 6 );

* for fixed profiles overwrite upper and lower profile
storage_levelProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,"lower")
    $storage_level_hasProfile(nodesModelToCalc,storage_techs,vintage,"fixed")
    = storage_levelProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,"fixed");

storage_levelProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,"upper")
    $storage_level_hasProfile(nodesModelToCalc,storage_techs,vintage,"fixed")
    = storage_levelProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,"fixed");

* weighted average for a real sum of units upper limits, plain average if one region has an upper limit of inf
parameter storage_levelProfile(timeModel,nodesModel,years,storage_techs,vintage,pc_storage_levelProfile);
storage_levelProfile(timeModelToCalc,storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage),"upper")
    = storage_techParam(storage_techs,vintage,"levelUpperLimit");
storage_levelProfile(timeModelToCalc,storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage),"lower")
    = storage_techParam(storage_techs,vintage,"levelLowerLimit");

set storage_finiteUnitLimit(nodesModelToCalc,yearsToCalc,storage_techs);
storage_finiteUnitLimit(nodesModelToCalc,yearsToCalc,storage_techs) = sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit")) > 0
                                                 and sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit")) < inf;

storage_levelProfile(timeModelToCalc,storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage),pc_storage_levelProfile)
    $( storage_level_hasProfile(nodesModelToCalc,storage_techs,vintage,pc_storage_levelProfile)
        and storage_finiteUnitLimit(nodesModelToCalc,yearsToCalc,storage_techs)) 
    = round(
    sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc),
            storage_levelProfileIn(timeModelToCalc,nodesData,storage_techs,vintage,pc_storage_levelProfile)
            * storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit") )
    / sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc),
            storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit"))
    , 6 );    

storage_levelProfile(timeModelToCalc,storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage),pc_storage_levelProfile)
    $( storage_level_hasProfile(nodesModelToCalc,storage_techs,vintage,pc_storage_levelProfile)
        and sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc),
                    storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit")) = inf )
    = round(
    sum(nodesData$(aggregateNodesModel(nodesData,nodesModelToCalc)
                    and storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit") = inf ),
            storage_levelProfileIn(timeModelToCalc,nodesData,storage_techs,vintage,pc_storage_levelProfile))
    / sum(nodesData$(aggregateNodesModel(nodesData,nodesModelToCalc)
                    and storage_reservoirParamIn(nodesData,yearsToCalc,storage_techs,"unitsUpperLimit") = inf ),
            1)
    , 6 );

* for fixed profiles overwrite upper and lower profile
storage_levelProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,"lower")
    $storage_level_hasProfile(nodesModelToCalc,storage_techs,vintage,"fixed")
    = storage_levelProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,"fixed");

storage_levelProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,"upper")
    $storage_level_hasProfile(nodesModelToCalc,storage_techs,vintage,"fixed")
    = storage_levelProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,"fixed");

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
storage_unitsBuild.lo(nodesModelToCalc,yearsToCalc,storage_techs,vintage) 
    $storage_availTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
    = storage_reservoirParam(nodesModelToCalc,yearsToCalc,storage_techs,'unitsBuild');
storage_unitsBuild.fx(nodesModel,years,storage_techs,vintage)
        $storage_reservoirParam(nodesModel,years,storage_techs,"noExpansion")
    = storage_unitsBuild.l(nodesModel,years,storage_techs,vintage);

storage_unitsDecom.l(nodesModel,years,storage_techs,vintage)
    = sum(years_a$(years_a.val <= years.val - storage_techParam(storage_techs,vintage,'LifeTime')),
        storage_unitsBuild.l(nodesModel,years_a,storage_techs,vintage));
storage_unitsDecom.l(nodesModel,years,storage_techs,vintage)
    = storage_unitsDecom.l(nodesModel,years,storage_techs,vintage)
    - sum(years_a$(years_a.val < years.val),
        storage_unitsDecom.l(nodesModel,years_a,storage_techs,vintage));
storage_unitsDecom.l(nodesModel,years,storage_techs,vintage)
    $(storage_unitsDecom.l(nodesModel,years,storage_techs,vintage) < 0) = 0;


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
  Eq_storage_losses(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Stored commodities lost due to self discharge."
  Eq_storage_unitsBalanceStates(nodesModel,years,storage_techs,vintage
    ) "Currently available units must have been built at some point in time and have some state of degradation."
  Eq_storage_unitsUpperLimitPerState(nodesModel,years,yearsCom,storage_techs,vintage
    ) "There cannot be more units from a certain year than the amount built in that year."
  Eq_storage_unitsInaccessibleStates(nodesModel,years,yearsCom,storage_techs,vintage,decay_states
    ) "Some combinations of decay state and year of commission are inaccessible."
  Eq_storage_unitsStatesNoRecovery(nodesModel,years,yearsCom,storage_techs,vintage,decay_states
    ) "There is no recovery."
  Eq_storage_cRateLimit(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Limit charging rate based on unit capacity."
  Eq_storage_eRateLimit(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Limit discharging rate based on unit capacity."

  Eq_storage_levelStateSum(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Sum of decay class storage levels is the global level."
  Eq_storage_levelUpperLimitPerAge(timeModel,nodesModel,years,yearsCom,storage_techs,vintage,commodity
    ) "Upper bound for units of a certain state."
  Eq_storage_chargingPerAge(timeModel,nodesModel,years,yearsCom,storage_techs,vintage,commodity
    ) "Positive change in state of charge is influx for each decay class."
  Eq_storage_chargeBasedDecayDistribution(nodesModel,years,yearsCom,storage_techs,vintage,commodity
    ) "Determine decay states of storage units."
  Eq_storage_unitsDecomStateSum(nodesModel,years,storage_techs,vintage
    ) "All decomminsioned units must have a decay state."
  Eq_storage_unitsDecay(nodesModel,years,yearsCom,storage_techs,vintage,decay_states
    ) "Only allow one range of decay states per year and age group."
  Eq_storage_unitsDecay_onlyOneRange(nodesModel,years,yearsCom,storage_techs,vintage
    ) "Limit usable decay states to one range, i.e., two neighboring states."

  Eq_storage_unitsSoC_sum(timeModel,nodesModel,years,storage_techs,vintage
    ) "Every unit has a state of charge."
  Eq_storage_levelSoC(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Every unit has a state of charge."

  Eq_storage_unitsSoC(timeModel,nodesModel,years,storage_techs,vintage,soc_statesIn
    ) "Number of units in particular SoC."
  Eq_storage_unitsSoC_onlyOneRange(timeModel,nodesModel,years,storage_techs,vintage
    ) "Limit usable SoC states to one range, i.e., two neighboring states."
    
  Eq_storage_unitsSoC2(timeModel,nodesModel,years,storage_techs,vintage,soc_statesIn)
  Eq_storage_unitsSoC_onlyOneRangeLower(timeModel,nodesModel,years,storage_techs,vintage,commodity,soc_statesIn)
  Eq_storage_unitsSoC_onlyOneRangeUpper(timeModel,nodesModel,years,storage_techs,vintage,commodity,soc_statesIn)
    
  Eq_storage_cRateLimit_SoC(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Limit charging rate based on unit capacity."
  Eq_storage_eRateLimit_SoC(timeModel,nodesModel,years,storage_techs,vintage,commodity
    ) "Limit discharging rate based on unit capacity."
  ;


* ==== equation definition ====

Eq_storage_unitsBalance(nodesModelSel,years,storage_techs,vintage)
    $(storage_usedTech(nodesModelSel,years,storage_techs,vintage)
        or storage_usedTech(nodesModelSel,years-1,storage_techs,vintage))
    ..
    storage_unitsTotal(nodesModelSel,years,storage_techs,vintage)
    =e= 
    storage_unitsTotal(nodesModelSel,years-1,storage_techs,vintage)
        $(storage_usedTech(nodesModelSel,years-1,storage_techs,vintage)
            or storage_usedTech(nodesModelSel,years-1,storage_techs,vintage))
    + storage_unitsBuild(nodesModelSel,years,storage_techs,vintage)
        $storage_availTech(nodesModelSel,years,storage_techs,vintage)
    - storage_unitsDecom(nodesModelSel,years,storage_techs,vintage)
        $(storage_usedTech(nodesModelSel,years,storage_techs,vintage)
            or storage_usedTech(nodesModelSel,years-1,storage_techs,vintage));

* Eq_storage_unitsBalance(nodesModelSel,yearsSel,storage_techs,vintage)
*     $storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage)
*     ..
*     storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
*     =e= 
*     sum(years$(years.val <= yearsSel.val 
*             and years.val > yearsSel.val - storage_techParam(storage_techs,vintage,'LifeTime')), 
*         storage_unitsBuild(nodesModelSel,years,storage_techs,vintage)
*             $storage_availTech(nodesModelSel,years,storage_techs,vintage)) 
*     - sum(years$(years.val <= yearsSel.val
*             and years.val > yearsSel.val - storage_techParam(storage_techs,vintage,'LifeTime')), 
*         storage_unitsDecom(nodesModelSel,years,storage_techs,vintage)
*             $storage_usedTech(nodesModelSel,years,storage_techs,vintage));

Eq_storage_unitsFixedDecom(nodesModelSel,yearsSel(years),storage_techs,vintage)
    $((storage_usedTech(nodesModelSel,years,storage_techs,vintage)
        or storage_usedTech(nodesModelSel,years-1,storage_techs,vintage))
        and not storage_techParam(storage_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years_a$(years_a.val <= years.val - storage_techParam(storage_techs,vintage,'LifeTime')), 
        storage_unitsBuild(nodesModelSel,years_a,storage_techs,vintage)
            $storage_availTech(nodesModelSel,years_a,storage_techs,vintage))
    =e=
    sum(years_a$(years_a.val <= years.val), 
        storage_unitsDecom(nodesModelSel,years_a,storage_techs,vintage)
            $(storage_usedTech(nodesModelSel,years_a,storage_techs,vintage)
                or storage_usedTech(nodesModelSel,years_a-1,storage_techs,vintage)));

Eq_storage_unitsFreeDecom(nodesModelSel,yearsSel(years),storage_techs,vintage)
    $((storage_usedTech(nodesModelSel,years,storage_techs,vintage)
        or storage_usedTech(nodesModelSel,years-1,storage_techs,vintage))
        and storage_techParam(storage_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years_a$(years_a.val <= years.val - storage_techParam(storage_techs,vintage,'LifeTime')), 
        storage_unitsBuild(nodesModelSel,years_a,storage_techs,vintage)
            $storage_availTech(nodesModelSel,years_a,storage_techs,vintage))
    =l=
    sum(years_a$(years_a.val <= years.val), 
        storage_unitsDecom(nodesModelSel,years_a,storage_techs,vintage)
            $(storage_usedTech(nodesModelSel,years_a,storage_techs,vintage)
                or storage_usedTech(nodesModelSel,years_a-1,storage_techs,vintage)));

Eq_storage_unitsLowerLimit(nodesModelSel,yearsSel,storage_techs)
    $(storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsLowerLimit') > 0 )
    ..
    sum(vintage$storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage),
        storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage))
    =g= 
    storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,"unitsLowerLimit");
    
Eq_storage_unitsUpperLimit(nodesModelSel,yearsSel,storage_techs)
    $(storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit') >= 0
        and storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit') < +inf )
    ..
    sum(vintage$storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage),
        storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage))
    =l= 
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
    * sum((decay_states,yearsCom)$storage_usedDecay(storage_techs,vintage,decay_states), (storage_decayParam(storage_techs,vintage,decay_states,"remainingCapacity")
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
            + sum(years$(years.val <= yearsSel.val), storage_unitsStateTrackerDecom(nodesModelSel,years,yearsCom,storage_techs,vintage,decay_states)))
    =e=
    storage_unitsBuild(nodesModelSel,yearsCom,storage_techs,vintage)$(yearsCom.val <= yearsSel.val);
    
Eq_storage_unitsInaccessibleStates(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states)
    $( storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage) and ((yearsCom.val > yearsSel.val) or not storage_usedDecay(storage_techs,vintage,decay_states)))
    ..
    storage_unitsStateTracker(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states) =e= 0;

alias(decay_states, dc_states);
Eq_storage_unitsStatesNoRecovery(nodesModelSel,yearsSel(yearsToCalc),yearsCom,storage_techs,vintage,decay_states)
    $(storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage)
      and yearsToCalc.val > yearsCom.val
      and storage_usedDecay(storage_techs,vintage,decay_states))
    ..
    sum(dc_states$(storage_usedDecay(storage_techs,vintage,dc_states) and storage_decayParam(storage_techs,vintage,dc_states,"maxFullCycles") <= storage_decayParam(storage_techs,vintage,decay_states,"maxFullCycles")),
            storage_unitsStateTracker(nodesModelSel,yearsToCalc,yearsCom,storage_techs,vintage,dc_states)
            + sum(years$(years.val <= yearsToCalc.val), storage_unitsStateTrackerDecom(nodesModelSel,years,yearsCom,storage_techs,vintage,dc_states)))
    =l=
    sum(dc_states$(storage_usedDecay(storage_techs,vintage,dc_states) and storage_decayParam(storage_techs,vintage,dc_states,"maxFullCycles") <= storage_decayParam(storage_techs,vintage,decay_states,"maxFullCycles")),
            storage_unitsStateTracker(nodesModelSel,yearsToCalc-1,yearsCom,storage_techs,vintage,dc_states)
            + sum(years$(years.val < yearsToCalc.val), storage_unitsStateTrackerDecom(nodesModelSel,years,yearsCom,storage_techs,vintage,dc_states)));

Eq_storage_losses(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    ..
    storage_losses(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =e=
    - storage_level(timeModelToCalc--1,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    * storage_sizeParam(storage_techs,vintage,commodity,"selfdischarge")
    + storage_sizeParam(storage_techs,vintage,commodity,"selfdischargeAbs")
    - storage_sizeParam(storage_techs,vintage,commodity,"size")
    * sum(soc_states$storage_usedTechSoCState(storage_techs,vintage,soc_states), storage_unitsSoC(timeModelToCalc--1,nodesModelSel,yearsSel,storage_techs,vintage,soc_states)
                                                                               * storage_SoCParam(storage_techs,vintage,soc_states,"SoC")
                                                                               * storage_SoCParam(storage_techs,vintage,soc_states,"selfdischarge"))$storage_validSoCRange(storage_techs,vintage);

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
        
alias(decay_states, decay_states_a, decay_states_b);
Eq_storage_unitsDecay(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states)
    $(storage_techParam(storage_techs,vintage,"useChargeDecay") and storage_techParam(storage_techs,vintage,"sequentialDecay"))
    ..
    sum(decay_states_a$((storage_decayParam(storage_techs,vintage,decay_states_a,"maxFullCycles") = storage_decayParam(storage_techs,vintage,decay_states,"maxFullCycles")
                      or storage_decayParam(storage_techs,vintage,decay_states_a,"maxFullCycles")
                                       = smax(decay_states_b$(storage_decayParam(storage_techs,vintage,decay_states_b,"maxFullCycles") < storage_decayParam(storage_techs,vintage,decay_states,"maxFullCycles")
                                                            and storage_usedDecay(storage_techs,vintage,decay_states_b)),
                                                            storage_decayParam(storage_techs,vintage,decay_states_b,"maxFullCycles")))
                      and storage_usedDecay(storage_techs,vintage,decay_states_a)),
        storage_unitsStateTracker_activeRange(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states_a))
    * storage_bigM(storage_techs,vintage)
    =g=
    storage_unitsStateTracker(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states);

Eq_storage_unitsDecay_onlyOneRange(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage)
    $(storage_techParam(storage_techs,vintage,"useChargeDecay") and storage_techParam(storage_techs,vintage,"sequentialDecay"))
    ..
    sum(decay_states$storage_usedDecay(storage_techs,vintage,decay_states), storage_unitsStateTracker_activeRange(nodesModelSel,yearsSel,yearsCom,storage_techs,vintage,decay_states)) =e= 1;

alias(soc_states, soc_states_a, soc_states_b);
Eq_storage_unitsSoC(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,soc_states)
    $(storage_validSoCRange(storage_techs,vintage) and storage_techParam(storage_techs,vintage,"sequentialSoC"))
    ..
    sum(soc_states_a$((storage_SoCParam(storage_techs,vintage,soc_states_a,"SoC") = storage_SoCParam(storage_techs,vintage,soc_states,"SoC")
                      or storage_SoCParam(storage_techs,vintage,soc_states_a,"SoC")
                                       = smax(soc_states_b$(storage_SoCParam(storage_techs,vintage,soc_states_b,"SoC") < storage_SoCParam(storage_techs,vintage,soc_states,"SoC")
                                                            and storage_usedTechSoCState(storage_techs,vintage,soc_states_b)),
                                                            storage_SoCParam(storage_techs,vintage,soc_states_b,"SoC")))
                      and storage_usedTechSoCState(storage_techs,vintage,soc_states_a)),
        storage_unitsSoC_activeRange(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states_a))
    * storage_bigM(storage_techs,vintage)
    =g=
    storage_unitsSoC(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states);
    
Eq_storage_unitsSoC_onlyOneRange(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage)
    $(storage_validSoCRange(storage_techs,vintage) and storage_techParam(storage_techs,vintage,"sequentialSoC"))
    ..
    sum(soc_states$storage_usedTechSoCState(storage_techs,vintage,soc_states), storage_unitsSoC_activeRange(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states)) =e= 1;
    
Eq_storage_unitsSoC2(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,soc_states)
    $(storage_validSoCRange(storage_techs,vintage)
      and storage_techParam(storage_techs,vintage,"sequentialSoC")
      and storage_usedTechSoCState(storage_techs,vintage,soc_states))
    ..
    storage_unitsSoC_active(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states)
    * storage_bigM(storage_techs,vintage)
    =g=
    storage_unitsSoC(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states);
    
Eq_storage_unitsSoC_onlyOneRangeLower(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,commodity,soc_states)
    $(storage_validSoCRange(storage_techs,vintage)
      and storage_techParam(storage_techs,vintage,"sequentialSoC")
      and storage_usedTechSoCState(storage_techs,vintage,soc_states)
      and storage_SoCParam(storage_techs,vintage,soc_states,"SoC") > 0)
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    - storage_sizeParam(storage_techs,vintage,commodity,"size") * storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
    * smax(soc_states_a$(storage_SoCParam(storage_techs,vintage,soc_states_a,"SoC") < storage_SoCParam(storage_techs,vintage,soc_states,"SoC")
                                                            and storage_usedTechSoCState(storage_techs,vintage,soc_states_a)),
                        storage_SoCParam(storage_techs,vintage,soc_states_a,"SoC"))
    =g=
    - storage_bigM(storage_techs,vintage) * (1 - storage_unitsSoC_active(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states)) * storage_sizeParam(storage_techs,vintage,commodity,"size");
    
Eq_storage_unitsSoC_onlyOneRangeUpper(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,storage_techs,vintage,commodity,soc_states)
    $(storage_validSoCRange(storage_techs,vintage)
      and storage_techParam(storage_techs,vintage,"sequentialSoC")
      and storage_usedTechSoCState(storage_techs,vintage,soc_states)
      and storage_SoCParam(storage_techs,vintage,soc_states,"SoC") < 1)
    ..
    storage_sizeParam(storage_techs,vintage,commodity,"size") * storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
    * smin(soc_states_a$(storage_SoCParam(storage_techs,vintage,soc_states_a,"SoC") > storage_SoCParam(storage_techs,vintage,soc_states,"SoC")
                                                            and storage_usedTechSoCState(storage_techs,vintage,soc_states_a)),
                        storage_SoCParam(storage_techs,vintage,soc_states_a,"SoC"))
    - storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =g=
    - storage_bigM(storage_techs,vintage) * (1 - storage_unitsSoC_active(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,soc_states)) * storage_sizeParam(storage_techs,vintage,commodity,"size");
    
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
  Eq_storage_unitsTotalMIP
  Eq_storage_levelLowerLimit
  Eq_storage_levelUpperLimit
  Eq_storage_losses
  Eq_storage_unitsBalanceStates
  Eq_storage_unitsUpperLimitPerState
  Eq_storage_unitsInaccessibleStates
  Eq_storage_unitsStatesNoRecovery
  Eq_storage_cRateLimit
  Eq_storage_eRateLimit
  Eq_storage_levelStateSum
  Eq_storage_levelUpperLimitPerAge
  Eq_storage_chargeBasedDecayDistribution
  Eq_storage_chargingPerAge
  Eq_storage_unitsDecomStateSum
  Eq_storage_unitsDecay
  Eq_storage_unitsDecay_onlyOneRange
  
  Eq_storage_unitsSoC_sum
  Eq_storage_levelSoC

* SoC sequential conditions
  Eq_storage_unitsSoC
  Eq_storage_unitsSoC_onlyOneRange
  
*  Eq_storage_unitsSoC2
*  Eq_storage_unitsSoC_onlyOneRangeLower
*  Eq_storage_unitsSoC_onlyOneRangeUpper
/;
