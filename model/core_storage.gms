* SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
* SPDX-License-Identifier: BSD-3-Clause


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
* // # core_storage
* // ## Input Files
$onEmpty
$offListing
* // ### storage_reservoirParam
* // Storage reservoir parameters describe the expansion boundary conditions for storage.
* // {table_storage_reservoirParam} 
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

* // ### storage_techParam
* // Storage technology parameters describe the operational properties of the storage.
* // {table_storage_techParam} 
set pc_storage_techParam
    /
    lifeTime            "Technical life time of the unit for calculating decommissioning.",
    freeDecom           "Allow decommissioning of the unit before the end of the technical life time.",
    mipUnits            "Model the units of the technology as integer values.",
    levelLowerLimit     "Factor per unit for the lower limit of the storage level.",
    levelUpperLimit     "Factor per unit for the upper limit of the storage level."
    /;
table storage_techParam(storage_techs,vintage,pc_storage_techParam)
$onDelim
$if exist %gams.scrDir%/storage_techparam.csv $include %gams.scrDir%/storage_techparam.csv
$offDelim
$if not exist %gams.scrDir%/storage_techparam.csv $log "No technology parameters for storage units included"
;

* // ### storage_sizeParam
* // Storage size parameters set the size and self discharge rate of storage per unit and time step.
* // {table_storage_levelProfile} 
set pc_storage_sizeParam 
    / 
    size                "Coefficient for reservoir size per unit."
    selfdischarge       "Rate of self discharge per time step."
    /;
table storage_sizeParam(storage_techs,vintage,commodity,pc_storage_sizeParam)
$onDelim
$if exist %gams.scrDir%/storage_sizeparam.csv $include %gams.scrDir%/storage_sizeparam.csv
$offDelim
$if not exist %gams.scrDir%/storage_sizeparam.csv $log "No reservoir capacities and losses for storage units included"
;

* // ### storage_levelProfile
* // Storage level profiles set the limits of storage activities at an hourly level.
* // {table_storage_levelProfile} 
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
  ;


* ==== equation definition ====
* // ## Equations
* // ### Storage Units Balance
* // Ensures that the total units are consistent with the built and decommissioned units.
* // {Eq_storage_unitsBalance} 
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

* // ### Storage Units Fixed Decommission
* // Restricts the fixed decommissioning of storage units over the planning period.
* // {Eq_storage_unitsFixedDecom} 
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

* // ### Storage Units Free Decomission
* // Restricts the free decommissioning of storage units over the planning period.
* // {Eq_storage_unitsFreeDecom} 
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

* // ### Storage Units Lower Limit
* // Lower bound for the total number of storage units.
* // {Eq_storage_unitsLowerLimit} 
Eq_storage_unitsLowerLimit(nodesModelSel,yearsSel,storage_techs)
    $(storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsLowerLimit') > 0 )
    ..
    sum(vintage$storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage),
        storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage))
    =g= 
    storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,"unitsLowerLimit");

* // ### Storage Units Upper Limit
* // Upper bound for the total number of storage units.
* // {Eq_storage_unitsUpperLimit}     
Eq_storage_unitsUpperLimit(nodesModelSel,yearsSel,storage_techs)
    $(storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit') >= 0
        and storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,'unitsUpperLimit') < +inf )
    ..
    sum(vintage$storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage),
        storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage))
    =l= 
    storage_reservoirParam(nodesModelSel,yearsSel,storage_techs,"unitsUpperLimit");

* // ### Storage Units Total MIP
* // Fixes the total number of storage units to the corresponding integer variable.
* // {Eq_storage_unitsTotalMIP} 
Eq_storage_unitsTotalMIP(nodesModelSel,yearsSel,storage_techs,vintage)
    $( storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage)
        and storage_techParam(storage_techs,vintage,"mipUnits") = 1 )
    ..
    storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
    =e=
    storage_unitsTotal_MIP(nodesModelSel,yearsSel,storage_techs,vintage);

* // ### Storage Level Lower Limit
* // Lower limit on the storage level.
* // {Eq_storage_levelLowerLimit} 
Eq_storage_levelLowerLimit(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
        and storage_levelProfile(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,"lower") > 0)
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =g=
	storage_levelProfile(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,"lower")
    * storage_sizeParam(storage_techs,vintage,commodity,"size")
    * storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage);

* // ### Storage Level Upper Limit
* // Upper limit on the storage level.
* // {Eq_storage_levelUpperLimit} 
Eq_storage_levelUpperLimit(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    $(storage_usedTechCom(nodesModelSel,yearsSel,storage_techs,vintage,commodity)
        and storage_levelProfile(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,"upper") >= 0)
    ..
    storage_level(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,commodity)
    =l=
    storage_levelProfile(timeModelSel,nodesModelSel,yearsSel,storage_techs,vintage,"upper")
    * storage_sizeParam(storage_techs,vintage,commodity,"size")
    * storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage);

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
/;
