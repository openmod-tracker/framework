
* ==== declaration of variables ====

integer variables
  converter_unitsTotal_MIP(nodesModel,years,converter_techs,vintage
    ) "Total integer number of converter units in the system"
  converter_unitsOnline_MIP(timeModel,nodesModel,years,converter_techs,vintage
    ) "Number of active converter units in the system"
  converter_unitsUsingActivity_MIP(timeModel,nodesModel,years,converter_techs,vintage,activity
    ) "Number of units actively using a specific activity"

positive variables
  converter_unitsBuild(nodesModel,years,converter_techs,vintage
    ) "Number of converter units built"
  converter_unitsDecom(nodesModel,years,converter_techs,vintage
    ) "Number of converter units decommissioned"
  converter_unitsTotal(nodesModel,years,converter_techs,vintage
    ) "Total number of active converter units in the system"

  converter_activity(timeModel,nodesModel,years,converter_techs,vintage,activity
    ) "Activation level per unit and activity as a factor. 1 corresponds to 1 unit under full load."
  converter_unitStartups(timeModel,nodesModel,years,converter_techs,vintage
	) "Number of units coming online"
  converter_unitShutdowns(timeModel,nodesModel,years,converter_techs,vintage
	) "Number of units going offline"
  ;


* ==== collect input data from future interface modules ====
$offListing
$onEmpty
set pc_converter_capacityParam
    /
    unitsBuild          "Exogenous given units to be built in a given year",
    unitsLowerLimit     "Lower limit on total units for all vintage classes",
    unitsUpperLimit     "Upper limit on total number of units of all vintage classes",
    unitsDelta          "Maximum allowed delta of units per year",
    optimize            "Allow additional investments"
    /;
table converter_capacityParamIn(nodesData,years,converter_techs,pc_converter_capacityParam)
$onDelim
$if exist %gams.scrDir%/converter_capacityParam.csv $include %gams.scrDir%/converter_capacityParam.csv
$offDelim
$if not exist %gams.scrDir%/converter_capacityParam.csv $log "No bounds for converter units included"
;

parameter converter_capacityParam(nodesModel,years,converter_techs,pc_converter_capacityParam);
$batinclude %aggregateNodes% converter_capacityParam(nodesModel,years,converter_techs,pc_converter_capacityParam) converter_capacityParamIn(nodesData,years,converter_techs,pc_converter_capacityParam) sum
$batinclude %aggregateNodes% converter_capacityParam(nodesModel,years,converter_techs,"optimize")                 converter_capacityParamIn(nodesData,years,converter_techs,"optimize")                 smax


* ==== functionality parameter for resilience ======
$iftheni.functionality %method%==solve_resilience

table converter_functionalityParamIn(nodesData,years,converter_techs,timeModel)
$include %DATADIR%/converter_functionalityParam.dat
;
parameter converter_functionalityParam(nodesModel,years,converter_techs,timeModel);
converter_functionalityParam(nodesModel,years,converter_techs,timeModel) = 1.0;

parameter converter_functionalityParam_dummy(nodesModel,years,converter_techs,timeModel);
$batinclude %aggregateNodes% converter_functionalityParam_dummy(nodesModel,years,converter_techs,timeModel) converter_functionalityParamIn(nodesData,years,converter_techs,timeModel) smin

converter_functionalityParam(nodesModel,years,converter_techs,timeModel)
   $(converter_functionalityParam_dummy(nodesModel,years,converter_techs,timeModel) < 1
   AND converter_functionalityParam_dummy(nodesModel,years,converter_techs,timeModel) > 0)
         = converter_functionalityParam_dummy(nodesModel,years,converter_techs,timeModel);

$endif.functionality


set pc_converter_techParam
    /
    lifeTime            "Technical lifetime of the unit for calculating decommissioning.",
    freeDecom           "Allow decommissioning of the unit before the end of the technical life time.",
    mipUnits            "Model the units of the technology as integer values.",
	mipDispatch         "Track online state of units as integer values.",
    activityLowerLimit  "Lower limit for the sum of all activity factors.",
    activityUpperLimit  "Upper limit for the sum of all activity factors.",
    activityRampLimit   "Maximum change of total activity per unit and timestep.",
	startupLimit		"Number of startup allowed per unit.",
	minUptime			"Minimum number of simulation intervals a unit is required to remain online after startup.",
	minDowntime			"Minimum number of simulation intervals a unit is required to remain offline after shutdown.",
	mipPartialLoadMin  	"This parameter indicates if at least one of the units' activities has a minimum load requirement.",
    mipPartialLoadMax  	"This parameter indicates if at least one of the units' activities has a maximum load requirement.",
    mipDetailedPartialLoad   "Units in a certain mode can access all activities which do not require a stricter mode. This increases computational complexity."
    /;
table converter_techParam(converter_techs,vintage,pc_converter_techParam)
$onDelim
$if exist %gams.scrDir%/converter_techParam.csv $include %gams.scrDir%/converter_techParam.csv
$offDelim
$if not exist %gams.scrDir%/converter_techParam.csv $log "No technology parameters for converter units included"
;

set pc_converter_activityProfile
    /
    lower               "Lower profile for converter activity"
    upper               "Upper profile for converter activity"
    fixed               "Fixed profile for converter activity"
    /;
table converter_activityProfileLoad(nodesData,converter_techs,vintage,pc_converter_activityProfile,timeModel)
$onDelim
$if exist %gams.scrDir%/converter_activityProfile.csv $include %gams.scrDir%/converter_activityProfile.csv
$offDelim
$if not exist %gams.scrDir%/converter_activityProfile.csv $log "No time series for converter activity limits included."
;
parameter converter_activityProfileIn(timeModel,nodesData,converter_techs,vintage,pc_converter_activityProfile);
option converter_activityProfileIn < converter_activityProfileLoad;


set pc_converter_coefficient
    / 
    coefficient         "Coefficents for commodities per activity. Negative values indicate inputs, postive values outputs."
	minLoad				"Minimum required total unit load to gain access to this activity."
	maxLoad				"Maximum allowed total unit load to gain access to this activity."
    /;
table converter_coefficient(converter_techs,vintage,activity,commodity,pc_converter_coefficient)
$ondelim
$if exist %gams.scrDir%/converter_coefficient.csv $include %gams.scrDir%/converter_coefficient.csv
$if not exist %gams.scrDir%/converter_coefficient.csv $if exist %gams.scrDir%/converter_activityParam.csv $include %gams.scrDir%/converter_activityParam.csv
$if not exist %gams.scrDir%/converter_coefficient.csv $if exist %gams.scrDir%/converter_activityParam.csv $log "Project is still using the old file name converter_activityParam.dat, please change it to converter_activityParam.dat in the future"
$offdelim
$if not exist %gams.scrDir%/converter_coefficient.csv $if not exist %gams.scrDir%/converter_activityParam.csv $log "No coefficients for converter activities included"
;

table converter_coefficientProfileLoad(nodesData,years,converter_techs,vintage,activity,commodity,timeModel)
$ondelim
$if exist %gams.scrDir%/converter_coefficientProfile.csv $include %gams.scrDir%/converter_coefficientProfile.csv
$offdelim
$if not exist %gams.scrDir%/converter_coefficientProfile.csv $log "No time dependent coefficients for converter activities included"
;
$offEmpty
$onListing

parameter converter_coefficientProfileIn(timeModel,nodesData,years,converter_techs,vintage,activity,commodity);
option converter_coefficientProfileIn < converter_coefficientProfileLoad;

* ==== aggregation of time series ====
* weighted average for a real sum of units upper limits, plain average if one region has an upper limit of inf
parameter converter_activityProfile(timeModel,nodesModel,years,converter_techs,vintage,pc_converter_activityProfile);
converter_activityProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,pc_converter_activityProfile)
    $( sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
                    converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsUpperLimit")) > 0 
       and sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
                    converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsUpperLimit")) < inf )
    = round(
    sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
            converter_activityProfileIn(timeModelToCalc,nodesData,converter_techs,vintage,pc_converter_activityProfile) 
            * converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsUpperLimit") )
    / sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
            converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsUpperLimit"))
    , 4 );

converter_activityProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,pc_converter_activityProfile)
    $( sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
                    converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsUpperLimit")) = inf )
    = round(
    sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
            converter_activityProfileIn(timeModelToCalc,nodesData,converter_techs,vintage,pc_converter_activityProfile))
    / sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 1)
    , 4 );


* ==== parameter modifications ====

set converter_activity_hasUpperProfile(nodesModel,years,converter_techs,vintage);
converter_activity_hasUpperProfile(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    $sum(timeModelToCalc$converter_activityProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,"upper"), 1)
    = yes;

set converter_activity_hasLowerProfile(nodesModel,years,converter_techs,vintage);
converter_activity_hasLowerProfile(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    $sum(timeModelToCalc$converter_activityProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,"lower"), 1)
    = yes;

parameter converter_activity_upperProfile(timeModel,nodesModel,years,converter_techs,vintage);
converter_activity_upperProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    = converter_techParam(converter_techs,vintage,"activityUpperLimit");
converter_activity_upperProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    $converter_activity_hasUpperProfile(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    = converter_activityProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,"upper");

parameter converter_activity_lowerProfile(timeModel,nodesModel,years,converter_techs,vintage);
converter_activity_lowerProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    = converter_techParam(converter_techs,vintage,"activityLowerLimit");
converter_activity_lowerProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    $converter_activity_hasLowerProfile(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    = converter_activityProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,"lower");


* ==== floor mip converter units to integer values ====
converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsLowerLimit")
    $sum(vintage, converter_techParam(converter_techs,vintage,"mipUnits"))
    = floor(converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsLowerLimit"));
converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsUpperLimit")
    $sum(vintage, converter_techParam(converter_techs,vintage,"mipUnits"))
    = ceil(converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsUpperLimit"));

* ==== prepare partial load behavior parameters ====

* set disabled max load requirements to 1 to avoid excessive logical expressions later on
alias(commodity, com);
converter_activityParam(converter_techs,vintage,activity,commodity,"maxLoad")
    $((converter_activityParam(converter_techs,vintage,activity,commodity,"maxLoad") = 0)
      and smax(com, converter_activityParam(converter_techs,vintage,activity,com,"coefficient") <> 0))
    = 1;

* indicate that at least one activity of a technology makes use of partial load behavior
converter_techParam(converter_techs,vintage,"mipPartialLoadMin") = smax((activity,commodity)
                                                                         $(converter_activityParam(converter_techs,vintage,activity,commodity,"coefficient") <> 0),
                                                                         converter_activityParam(converter_techs,vintage,activity,commodity,"minLoad")) > 0;
converter_techParam(converter_techs,vintage,"mipPartialLoadMax") = smin((activity,commodity)
                                                                         $(converter_activityParam(converter_techs,vintage,activity,commodity,"coefficient") <> 0), 
                                                                         converter_activityParam(converter_techs,vintage,activity,commodity,"maxLoad")) < 1;
    
* setting up a requirements parameter to avoid having to cycle through commodities in equations
set pc_converter_activityRequirements
    /
    minLoad             "Lower profile for converter activity"
    maxLoad             "Upper profile for converter activity"
    /;
parameter converter_activityRequirements(converter_techs,vintage,activity,pc_converter_activityRequirements);
converter_activityRequirements(converter_techs,vintage,activity,"minLoad") = smax(commodity, converter_activityParam(converter_techs,vintage,activity,commodity,"minLoad"));
converter_activityRequirements(converter_techs,vintage,activity,"maxLoad") = smin(commodity, converter_activityParam(converter_techs,vintage,activity,commodity,"maxLoad"));

* ==== activate MIP units for MIP dispatch technologies ====

* require integer unit counts if online state is to be tracked
converter_techParam(converter_techs,vintage,"mipUnits")
    $converter_techParam(converter_techs,vintage,"mipDispatch")
    = 1;

* ==== calculation of mappings ====

* Technologies with a lifeTime > 0 are available
set converter_availTech(nodesModel,years,converter_techs,vintage);
converter_availTech(nodesModel,years,converter_techs,vintage)
    $(vintage.val = smax(vintage_a$(vintage_a.val <= years.val
        and converter_techParam(converter_techs,vintage_a,"lifeTime") > 0), vintage_a.val))
    = yes;

* Technologies to optimize become unavailable if they have an unitsUpperLimit of 0
converter_availTech(nodesModel,years,converter_techs,vintage)
    $(yearsToCalc(years) and converter_capacityParam(nodesModel,years,converter_techs,"unitsUpperLimit") = 0 )
    = no;

* Technologies already built become unavailable if they have an unitsBuild of 0
converter_availTech(nodesModel,years,converter_techs,vintage)
    $( ( not yearsToCalc(years)) and converter_capacityParam(nodesModel,years,converter_techs,"unitsBuild") = 0 )
    = no;

* Used technologies are available technologies over their technical lifeTime
set converter_usedTech(nodesModel,years,converter_techs,vintage);
converter_usedTech(nodesModel,yearsToCalc,converter_techs,vintage)
    $(vintage.val <= yearsToCalc.val
        and yearsToCalc.val <= smax(years$converter_availTech(nodesModel,years,converter_techs,vintage), 
                                            years.val + converter_techParam(converter_techs,vintage,"lifeTime"))
        ) = yes;

* Mapping for used activities and commodities
SET converter_usedActCom(converter_techs,vintage,activity,commodity);
option converter_usedActCom < converter_coefficient;

set converter_usedAct(converter_techs,vintage,activity);
option converter_usedAct < converter_usedActCom;

set converter_usedCom(converter_techs,vintage,commodity);
option converter_usedCom < converter_usedActCom;

set converter_usedTechAct(nodesModel,years,converter_techs,vintage,activity);
converter_usedTechAct(nodesModel,years,converter_techs,vintage,activity)
    $(converter_usedTech(nodesModel,years,converter_techs,vintage)
        and converter_usedAct(converter_techs,vintage,activity))
    = yes;


* ==== aggregation of time series ====

* derive upper and lower profiles then aggregate
set converter_activity_hasProfileIn(nodesData,converter_techs,vintage,pc_converter_activityProfile);
option converter_activity_hasProfileIn < converter_activityProfileIn;

set converter_activity_hasProfile(nodesModel,converter_techs,vintage,pc_converter_activityProfile);
converter_activity_hasProfile(nodesModelToCalc,converter_techs,vintage,pc_converter_activityProfile)
    = sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc),
            converter_activity_hasProfileIn(nodesData,converter_techs,vintage,pc_converter_activityProfile));

set converter_coefficient_hasProfileIn(nodesData,years,converter_techs,vintage,activity,commodity);
option converter_coefficient_hasProfileIn < converter_coefficientProfileIn;

set converter_coefficient_hasProfile(nodesModel,years,converter_techs,vintage,activity,commodity);
converter_coefficient_hasProfile(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity,commodity)
    = sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc),
            converter_coefficient_hasProfileIn(nodesData,yearsToCalc,converter_techs,vintage,activity,commodity));


* weighted average for a real sum of units upper limits, plain average if one region has an upper limit of inf
parameter converter_activityProfile(timeModel,nodesModel,years,converter_techs,vintage,pc_converter_activityProfile);
converter_activityProfile(timeModelToCalc,converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage),"upper")
    = converter_techParam(converter_techs,vintage,"activityUpperLimit");
converter_activityProfile(timeModelToCalc,converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage),"lower")
    = converter_techParam(converter_techs,vintage,"activityLowerLimit");

converter_activityProfile(timeModelToCalc,converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage),pc_converter_activityProfile)
    $( converter_activity_hasProfile(nodesModelToCalc,converter_techs,vintage,pc_converter_activityProfile)
        and sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
                    converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit")) > 0 
        and sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
                    converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit")) < inf )
    = round(
    sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc),
            converter_activityProfileIn(timeModelToCalc,nodesData,converter_techs,vintage,pc_converter_activityProfile) 
            * converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit") )
    / sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
            converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit"))
    , 6 );

converter_activityProfile(timeModelToCalc,converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage),pc_converter_activityProfile)
    $( converter_activity_hasProfile(nodesModelToCalc,converter_techs,vintage,pc_converter_activityProfile)
        and sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
                    converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit")) = inf )
    = round(
    sum(nodesData$(aggregateNodesModel(nodesData,nodesModelToCalc)
                    and converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit") = inf ), 
            converter_activityProfileIn(timeModelToCalc,nodesData,converter_techs,vintage,pc_converter_activityProfile))
    / sum(nodesData$(aggregateNodesModel(nodesData,nodesModelToCalc)
                    and converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit") = inf ), 
            1)
    , 6 );

* for fixed profiles overwrite upper and lower profile
converter_activityProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,"lower")
    $converter_activity_hasProfile(nodesModelToCalc,converter_techs,vintage,"fixed")
    = converter_activityProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,"fixed");
    
converter_activityProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,"upper")
    $converter_activity_hasProfile(nodesModelToCalc,converter_techs,vintage,"fixed")
    = converter_activityProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,"fixed");
    

* weighted average for a real sum of units upper limits, plain average if one region has an upper limit of inf
parameter converter_coefficientProfile(timeModel,nodesModel,years,converter_techs,vintage,activity,commodity);
converter_coefficientProfile(timeModelToCalc,converter_usedTechAct(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity),commodity)
    = converter_coefficient(converter_techs,vintage,activity,commodity,"coefficient");

converter_coefficientProfile(timeModelToCalc,converter_usedTechAct(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity),commodity)
    $( converter_coefficient_hasProfile(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity,commodity)
        and sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
                    converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit")) > 0 
        and sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
                    converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit")) < inf )
    = round(
    sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc),
            converter_coefficientProfileIn(timeModelToCalc,nodesData,yearsToCalc,converter_techs,vintage,activity,commodity) 
            * converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit") )
    / sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
            converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit"))
    , 6 );

converter_coefficientProfile(timeModelToCalc,converter_usedTechAct(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity),commodity)
    $( converter_coefficient_hasProfile(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity,commodity)
        and sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
                    converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit")) = inf )
    = round(
    sum(nodesData$(aggregateNodesModel(nodesData,nodesModelToCalc)
                    and converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit") = inf ), 
            converter_coefficientProfileIn(timeModelToCalc,nodesData,yearsToCalc,converter_techs,vintage,activity,commodity))
    / sum(nodesData$(aggregateNodesModel(nodesData,nodesModelToCalc)
                    and converter_capacityParamIn(nodesData,yearsToCalc,converter_techs,"unitsUpperLimit") = inf ), 
            1)
    , 6 );


* ==== floor mip converter units to integer values ====

converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsLowerLimit")
    $sum(vintage, converter_techParam(converter_techs,vintage,"mipUnits"))
    = floor(converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsLowerLimit"));
converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsUpperLimit")
    $sum(vintage, converter_techParam(converter_techs,vintage,"mipUnits"))
    = ceil(converter_capacityParam(nodesModelToCalc,yearsToCalc,converter_techs,"unitsUpperLimit"));
    
scalar converter_enableMIP;
converter_enableMIP = sum(converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage)$converter_techParam(converter_techs,vintage,"mipUnits"), 1 );


* ==== definition of variables ====

* Initialise Variables for UnitBuild and UnitDecom (necessary for pathOpt fixing)
converter_unitsBuild.l(nodesModel,years,converter_techs,vintage) = 0;
converter_unitsBuild.l(nodesModel,years,converter_techs,vintage)
        $converter_availTech(nodesModel,years,converter_techs,vintage)
    = converter_capacityParam(nodesModel,years,converter_techs,"unitsBuild");
converter_unitsBuild.l(nodesModel,years,converter_techs,vintage)
        $(converter_availTech(nodesModel,years,converter_techs,vintage)
            and converter_techParam(converter_techs,vintage,"mipUnits") = 1 )
    = floor(converter_capacityParam(nodesModel,years,converter_techs,"unitsBuild"));
converter_unitsDecom.l(nodesModel,years,converter_techs,vintage) = 0;

converter_unitsTotal_MIP.up(nodesModel,years,converter_techs,vintage)
    $(converter_usedTech(nodesModel,years,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipUnits") = 1 )
    = converter_capacityParam(nodesModel,years,converter_techs,"unitsUpperLimit");
	
converter_unitsOnline_MIP.up(timeModel,nodesModel,years,converter_techs,vintage)
    $(converter_usedTech(nodesModel,years,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipDispatch") = 1 )
    = converter_capacityParam(nodesModel,years,converter_techs,"unitsUpperLimit");


* ==== declaration of equations ====

equations
  Eq_converter_unitsBalance(nodesModel,years,converter_techs,vintage
    ) "Ensures the units balance over the planning period."
  Eq_converter_unitsFixedDecom(nodesModel,years,converter_techs,vintage
    ) "Restricts the fixed decommissioning of units over the planning period."
  Eq_converter_unitsFreeDecom(nodesModel,years,converter_techs,vintage
    ) "Restricts the free decommissioning of units over the planning period."
  Eq_converter_unitsUpperLimit(nodesModel,years,converter_techs
    ) "Upper bound for the total number of units."
  Eq_converter_unitsLowerLimit(nodesModel,years,converter_techs
    ) "Lower bound for the total number of units."
  Eq_converter_unitsFixedLimit(nodesModel,years,converter_techs
    ) "Fixed bound for the total number of units."
  Eq_converter_unitsTotalMIP(nodesModel,years,converter_techs,vintage
    ) "Fixes the total number of units to the corresponding integer variable"
  Eq_converter_activityUpperLimit(timeModel,nodesModel,years,converter_techs,vintage
    ) "Upper limit on the activity."
  Eq_converter_activityLowerLimit(timeModel,nodesModel,years,converter_techs,vintage
    ) "Lower bound for the total number of units."
  Eq_converter_activityFixedLimit(timeModel,nodesModel,years,converter_techs,vintage
    ) "Fixed activity."
  Eq_converter_dispatchableUnitsLimit(timeModel,nodesModel,years,converter_techs,vintage
    ) "Additional constraint on upper activity limit when unit online status is being tracked"
  Eq_converter_activityUpperLimitMIPDispatch(timeModel,nodesModel,years,converter_techs,vintage
    ) "Additional constraint on upper activity limit when unit online status is being tracked"
  Eq_converter_activityLowerLimitMIPDispatch(timeModel,nodesModel,years,converter_techs,vintage
    ) "Alternative constraint on lower activity limit when unit online status is being tracked"
  Eq_converter_activityStartups(timeModel,nodesModel,years,converter_techs,vintage
    ) "Variable counting the number of unit startups"
  Eq_converter_activityShutdowns(timeModel,nodesModel,years,converter_techs,vintage
    ) "Variable tracking the number of unit shutdowns"
  Eq_converter_limitStartups(nodesModel,years,converter_techs,vintage
    ) "Limit the number of startups cyccles a unit can perform."
  Eq_converter_minUptime(timeModel,nodesModel,years,converter_techs,vintage
    ) "Require recently started units to remain online for their respective minimum uptime."
  Eq_converter_minDowntime(timeModel,nodesModel,years,converter_techs,vintage
    ) "Require recently shut down units to remain offline for their respective minimum downtime."
  Eq_converter_activityUpperLimitDetailedPartLoadMinReq(timeModel,nodesModel,years,converter_techs,vintage,activity
    ) "Limit activity coefficients of activities with a given load requirement or stricter to the number of units in such modes."
  Eq_converter_activityUpperLimitDetailedPartLoadMaxReq(timeModel,nodesModel,years,converter_techs,vintage,activity
    ) "Limit activity coefficients of activities with a given load requirement or stricter to the number of units in such modes."
  Eq_converter_activityLowerLimitDetailedPartLoadMinReq(timeModel,nodesModel,years,converter_techs,vintage,activity
    ) "Enforce sufficient activity coefficients of activities with a given load requirement or less strict to the number of units in such modes."
  Eq_converter_noOnlineIdle(timeModel,nodesModel,years,converter_techs,vintage
    ) "Prevent the circumvention of requirements by keeping units online without using any modes."
  Eq_converter_rampLimit(timeModel,nodesModel,years,converter_techs,vintage
    ) "Restrict ramping up of unit activity"
  Eq_converter_activityUpperLimitPartLoad(timeModel,nodesModel,years,converter_techs,vintage,activity
    ) "Limit usage of an activity to corresponding units."
  Eq_converter_activityLowerLimitPartLoad(timeModel,nodesModel,years,converter_techs,vintage,activity
    ) "Limit usage of an activity to corresponding units."
  ;


* ==== equation definition ====

Eq_converter_unitsBalance(nodesModelSel,yearsSel,converter_techs,vintage)
    $converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
    ..
    converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage)
    =e=
     sum(years$(years.val <= yearsSel.val ),
        (  converter_unitsBuild(nodesModelSel,years,converter_techs,vintage)
                $converter_availTech(nodesModelSel,years,converter_techs,vintage)
         - converter_unitsDecom(nodesModelSel,years,converter_techs,vintage)
                $converter_usedTech(nodesModelSel,years,converter_techs,vintage)
          ));

Eq_converter_unitsFixedDecom(nodesModelSel,yearsSel,converter_techs,vintage)
    $( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and not converter_techParam(converter_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - converter_techParam(converter_techs,vintage,'LifeTime')),
        converter_unitsBuild(nodesModelSel,years,converter_techs,vintage)$converter_availTech(nodesModelSel,years,converter_techs,vintage))
    =e=
    sum(years$(years.val <= yearsSel.val),
        converter_unitsDecom(nodesModelSel,years,converter_techs,vintage)$converter_usedTech(nodesModelSel,years,converter_techs,vintage));

Eq_converter_unitsFreeDecom(nodesModelSel,yearsSel,converter_techs,vintage)
    $( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"freeDecom") = 1 )
    ..
    sum(years$(years.val <= yearsSel.val - converter_techParam(converter_techs,vintage,'LifeTime')),
        converter_unitsBuild(nodesModelSel,years,converter_techs,vintage)$converter_availTech(nodesModelSel,years,converter_techs,vintage))
    =l=
    sum(years$(years.val <= yearsSel.val),
        converter_unitsDecom(nodesModelSel,years,converter_techs,vintage)$converter_usedTech(nodesModelSel,years,converter_techs,vintage));

Eq_converter_unitsUpperLimit(nodesModelSel,yearsSel,converter_techs)
    $(converter_capacityParam(nodesModelSel,yearsSel,converter_techs,'unitsUpperLimit') >= 0
        and converter_capacityParam(nodesModelSel,yearsSel,converter_techs,'unitsUpperLimit') < +INF
        and converter_capacityParam(nodesModelSel,yearsSel,converter_techs,'unitsUpperLimit')
            <> converter_capacityParam(nodesModelSel,yearsSel,converter_techs,'unitsLowerLimit'))
    ..
    sum(vintage$converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage),
        converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage))
    =l=
    converter_capacityParam(nodesModelSel,yearsSel,converter_techs,"unitsUpperLimit");

Eq_converter_unitsLowerLimit(nodesModelSel,yearsSel,converter_techs)
    $(converter_capacityParam(nodesModelSel,yearsSel,converter_techs,'unitsLowerLimit') > 0
        and converter_capacityParam(nodesModelSel,yearsSel,converter_techs,'unitsLowerLimit')
            <> converter_capacityParam(nodesModelSel,yearsSel,converter_techs,'unitsUpperLimit'))
    ..
    sum(vintage$converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage),
        converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage))
    =g=
    converter_capacityParam(nodesModelSel,yearsSel,converter_techs,"unitsLowerLimit");
    
Eq_converter_unitsFixedLimit(nodesModelSel,yearsSel,converter_techs)
    $(converter_capacityParam(nodesModelSel,yearsSel,converter_techs,'unitsLowerLimit')
        = converter_capacityParam(nodesModelSel,yearsSel,converter_techs,'unitsUpperLimit'))
    ..
    sum(vintage$converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage),
        converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage))
    =e= 
    converter_capacityParam(nodesModelSel,yearsSel,converter_techs,"unitsUpperLimit");


Eq_converter_unitsTotalMIP(nodesModelSel,yearsSel,converter_techs,vintage)
    $( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipUnits") = 1 )
    ..
    converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage)
    =e=
    converter_unitsTotal_MIP(nodesModelSel,yearsSel,converter_techs,vintage);    

Eq_converter_activityLowerLimit(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
    $(converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_activityProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,"lower") > 0
        and converter_activityProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,"lower")
             <> converter_activityProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,"upper"))
		and converter_techParam(converter_techs,vintage,"mipDispatch") = 0 )
        and converter_techParam(converter_techs,vintage,"mipPartialLoadMin") = 0)
    ..
    sum(activity$converter_usedAct(converter_techs,vintage,activity),
        converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
    )
    =g=
    converter_activityProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,"lower")
    * converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage)
$iftheni.functionality %method%==solve_resilience
    * converter_functionalityParam(nodesModelSel,yearsSel,converter_techs,timeModelSel)
$endif.functionality
    ;

Eq_converter_activityLowerLimitMIPDispatch(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
    $(converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
		and converter_techParam(converter_techs,vintage,"mipDispatch") = 1 
        and converter_techParam(converter_techs,vintage,"mipPartialLoadMin") = 0)
    ..
    sum(activity$converter_usedAct(converter_techs,vintage,activity),
        converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity) 
    )
    =g=
    converter_activity_lowerProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
    * converter_unitsOnline_MIP(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage);

Eq_converter_activityUpperLimit(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
    $(converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_activityProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,"upper") >= 0
        and converter_activityProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,"upper")
             <> converter_activityProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,"lower"))
      and converter_techParam(converter_techs,vintage,"mipDispatch") = 0 )
    ..
    sum(activity$converter_usedAct(converter_techs,vintage,activity),
        converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
    )
    =l=
    converter_activityProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,"upper")
    * (converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage)$(converter_techParam(converter_techs,vintage,"mipDispatch") = 0)
$iftheni.functionality %method%==solve_resilience
    * converter_functionalityParam(nodesModelSel,yearsSel,converter_techs,timeModelSel)
$endif.functionality
    + converter_unitsOnline_MIP(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)$(converter_techParam(converter_techs,vintage,"mipDispatch") = 1));

Eq_converter_activityFixedLimit(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
    $(converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_activityProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,"lower")
             = converter_activityProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,"upper"))
    ..
    sum(activity$converter_usedAct(converter_techs,vintage,activity),
        converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
    )
    =e=
    converter_activityProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,"upper")
    * converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage)
$iftheni.functionality %method%==solve_resilience
    * converter_functionalityParam(nodesModelSel,yearsSel,converter_techs,timeModelSel)
$endif.functionality
    ;

Eq_converter_activityUpperLimitMIPDispatch(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
    $( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipDispatch") = 1 )
    ..
    sum(activity$converter_usedAct(converter_techs,vintage,activity),
        converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
    )
    =l=
    converter_activity_upperProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
    * converter_unitsOnline_MIP(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage);

Eq_converter_dispatchableUnitsLimit(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
    $( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipDispatch") = 1 )
	..
	converter_unitsOnline_MIP(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
	=l=
	converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage);

Eq_converter_activityStartups(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,converter_techs,vintage)
	$( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipDispatch") = 1 
        and (converter_techParam(converter_techs,vintage,"startupLimit") > 0
             or converter_techParam(converter_techs,vintage,"minUptime") > 0))
    ..
    converter_unitStartups(timeModelToCalc,nodesModelSel,yearsSel,converter_techs,vintage)
    =g=
	converter_unitsOnline_MIP(timeModelToCalc,nodesModelSel,yearsSel,converter_techs,vintage)-converter_unitsOnline_MIP(timeModelToCalc--1,nodesModelSel,yearsSel,converter_techs,vintage);

Eq_converter_activityShutdowns(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,converter_techs,vintage)
	$( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipDispatch") = 1 
        and converter_techParam(converter_techs,vintage,"minDowntime") > 0)
    ..
    converter_unitShutdowns(timeModelToCalc,nodesModelSel,yearsSel,converter_techs,vintage)
    =g=
	converter_unitsOnline_MIP(timeModelToCalc--1,nodesModelSel,yearsSel,converter_techs,vintage)-converter_unitsOnline_MIP(timeModelToCalc,nodesModelSel,yearsSel,converter_techs,vintage);

Eq_converter_limitStartups(nodesModelSel,yearsSel,converter_techs,vintage)
	$( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipDispatch") = 1
		and converter_techParam(converter_techs,vintage,"startupLimit") > 0)
    ..
    sum(timeModelToCalc, converter_unitStartups(timeModelToCalc,nodesModelSel,yearsSel,converter_techs,vintage))
	=l=
	converter_techParam(converter_techs,vintage,"startupLimit")
	* converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage);

alias(timeModelToCalc,ttc);
Eq_converter_minUptime(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,converter_techs,vintage)
	$( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipDispatch") = 1
		and converter_techParam(converter_techs,vintage,"minUptime") > 0)
    ..
    sum(ttc$(ord(ttc) >= ord(timeModelToCalc) - converter_techParam(converter_techs,vintage,"minUptime") and ord(ttc) <= ord(timeModelToCalc)-1), converter_unitStartups(ttc,nodesModelSel,yearsSel,converter_techs,vintage))
	=l=
	converter_unitsOnline_MIP(timeModelToCalc,nodesModelSel,yearsSel,converter_techs,vintage);

Eq_converter_minDowntime(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,converter_techs,vintage)
	$( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipDispatch") = 1
		and converter_techParam(converter_techs,vintage,"minDowntime") > 0)
    ..
    sum(ttc$(ord(ttc) >= ord(timeModelToCalc) - converter_techParam(converter_techs,vintage,"minDowntime") and ord(ttc) <= ord(timeModelToCalc)-1), converter_unitShutdowns(ttc,nodesModelSel,yearsSel,converter_techs,vintage))
	=l=
	converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage) - converter_unitsOnline_MIP(timeModelToCalc,nodesModelSel,yearsSel,converter_techs,vintage);

* this equation is meant to cause the units to activate particular mode counters to gain access to the corresponding activities
* activities are allowed to be used on units with stricter activity requirements but not the other way around
alias(activity, act);
Eq_converter_activityUpperLimitDetailedPartLoadMinReq(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
	$( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipPartialLoadMin") = 1
        and converter_techParam(converter_techs,vintage,"mipDetailedPartialLoad")) 
    ..
    sum(act$(converter_activityRequirements(converter_techs,vintage,act,"minLoad") >= converter_activityRequirements(converter_techs,vintage,activity,"minLoad")
             and converter_usedAct(converter_techs,vintage,act)),
    converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,act))
	=l=
	converter_activity_upperProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
    * sum(act$(converter_activityRequirements(converter_techs,vintage,act,"minLoad") >= converter_activityRequirements(converter_techs,vintage,activity,"minLoad")
               and converter_usedAct(converter_techs,vintage,act)),
    converter_unitsUsingActivity_MIP(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,act));

Eq_converter_activityUpperLimitDetailedPartLoadMaxReq(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
	$( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipPartialLoadMax") = 1
        and converter_techParam(converter_techs,vintage,"mipDetailedPartialLoad")) 
    ..
    sum(act$(converter_activityRequirements(converter_techs,vintage,act,"maxLoad") <= converter_activityRequirements(converter_techs,vintage,activity,"maxLoad")
             and converter_usedAct(converter_techs,vintage,act)),
    converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,act))
	=l=
    sum(act$(converter_activityRequirements(converter_techs,vintage,act,"maxLoad") <= converter_activityRequirements(converter_techs,vintage,activity,"maxLoad")
             and converter_usedAct(converter_techs,vintage,act)),
    min(converter_activityRequirements(converter_techs,vintage,act,"maxLoad"), converter_activity_upperProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage))
    * converter_unitsUsingActivity_MIP(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,act));

* this is equation is meant to enforce the lower limit requirements of activities in use
* loads produced by activities with less strict requirements can contribute to the minimum load requirement of strict activities but not the other way around
* because these activities can only run on units in the respectively strict activation state
Eq_converter_activityLowerLimitDetailedPartLoadMinReq(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
	$( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"mipPartialLoadMin") = 1
        and converter_techParam(converter_techs,vintage,"mipDetailedPartialLoad"))
    ..
    sum(act$(converter_activityRequirements(converter_techs,vintage,act,"minLoad") <= converter_activityRequirements(converter_techs,vintage,activity,"minLoad")
             and converter_usedAct(converter_techs,vintage,act)),
    converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,act))
	=g=
    sum(act$(converter_activityRequirements(converter_techs,vintage,act,"minLoad") <= converter_activityRequirements(converter_techs,vintage,activity,"minLoad")
             and converter_usedAct(converter_techs,vintage,act)),
    max(converter_activityRequirements(converter_techs,vintage,act,"minLoad"), converter_activity_lowerProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage))
    * converter_unitsUsingActivity_MIP(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,act));

* Simple one-activity-per-unit partial load equations
Eq_converter_activityUpperLimitPartLoad(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
	$( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and ((converter_techParam(converter_techs,vintage,"mipPartialLoadMin") = 1)
              or (converter_techParam(converter_techs,vintage,"mipPartialLoadMax") = 1))
        and not converter_techParam(converter_techs,vintage,"mipDetailedPartialLoad")) 
    ..
    converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
	=l=
	min(converter_activityRequirements(converter_techs,vintage,activity,"maxLoad"), converter_activity_upperProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage))
    * converter_unitsUsingActivity_MIP(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity);
    
Eq_converter_activityLowerLimitPartLoad(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
	$( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and ((converter_techParam(converter_techs,vintage,"mipPartialLoadMin") = 1)
              or (converter_techParam(converter_techs,vintage,"mipPartialLoadMax") = 1))
        and not converter_techParam(converter_techs,vintage,"mipDetailedPartialLoad")) 
    ..
    converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
	=g=
	max(converter_activityRequirements(converter_techs,vintage,activity,"minLoad"), converter_activity_lowerProfile(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage))
    * converter_unitsUsingActivity_MIP(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity);

Eq_converter_noOnlineIdle(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
	$( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and ((converter_techParam(converter_techs,vintage,"mipPartialLoadMin") = 1)
              or (converter_techParam(converter_techs,vintage,"mipPartialLoadMax") = 1))) 
    ..
    converter_unitsOnline_MIP(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)$(converter_techParam(converter_techs,vintage,"mipDispatch") = 1)
    + converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage)$(converter_techParam(converter_techs,vintage,"mipDispatch") = 0)
    =l=
    sum(activity$converter_usedAct(converter_techs,vintage,activity), converter_unitsUsingActivity_MIP(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity));

Eq_converter_rampLimit(timeModelSel(timeModelToCalc),nodesModelSel,yearsSel,converter_techs,vintage)
	$( converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)
        and converter_techParam(converter_techs,vintage,"activityRampLimit") > 0)
    ..
    sum(activity$converter_usedAct(converter_techs,vintage,activity), converter_activity(timeModelToCalc,nodesModelSel,yearsSel,converter_techs,vintage,activity)
                                    -converter_activity(timeModelToCalc--1,nodesModelSel,yearsSel,converter_techs,vintage,activity))
	=l=
	(converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage)$(converter_techParam(converter_techs,vintage,"mipDispatch") = 1)
    + converter_unitsOnline_MIP(timeModelToCalc,nodesModelSel,yearsSel,converter_techs,vintage)$(converter_techParam(converter_techs,vintage,"mipDispatch") = 0))
    * converter_techParam(converter_techs,vintage,"activityRampLimit");

* ==== model definition ====

Model M_core_converter
/
  Eq_converter_unitsBalance
  Eq_converter_unitsFixedDecom
  Eq_converter_unitsFreeDecom
  Eq_converter_unitsUpperLimit
  Eq_converter_unitsLowerLimit
  Eq_converter_unitsFixedLimit
  Eq_converter_unitsTotalMIP
  Eq_converter_activityUpperLimit
  Eq_converter_activityLowerLimit
  Eq_converter_activityFixedLimit
  Eq_converter_dispatchableUnitsLimit
  Eq_converter_activityUpperLimitMIPDispatch
  Eq_converter_activityLowerLimitMIPDispatch
  Eq_converter_activityStartups
  Eq_converter_activityShutdowns
  Eq_converter_limitStartups
  Eq_converter_minUptime
  Eq_converter_minDowntime
  Eq_converter_activityUpperLimitDetailedPartLoadMinReq
  Eq_converter_activityUpperLimitDetailedPartLoadMaxReq
  Eq_converter_activityLowerLimitDetailedPartLoadMinReq
  Eq_converter_activityUpperLimitPartLoad
  Eq_converter_activityLowerLimitPartLoad
  Eq_converter_noOnlineIdle
  Eq_converter_rampLimit
/;
