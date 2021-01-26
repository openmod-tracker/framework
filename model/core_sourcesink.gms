
* ==== declaration of variables ====

variables
  sourcesink_flow(timeModel,nodesModel,years,sourcesink_techs,commodity
    ) "Flows from sources across the system border"
;
positive variables
  sourcesink_rescaleFactor(nodesModel,years,sourcesink_techs,commodity
    ) "Scaling factor for the profile"
;


* ==== collect input data from future interface modules ====
$offListing
$onEmpty

set pc_sourcesink_config
    /
    rescaleProfile          "Allows rescaling of the profiles with a variable value"
    rescaleWeight           "Weighting factor for profiles to rescale during aggregation"
    usesFixedProfile        "Fixed time series for flows from source / to sink"
    usesLowerProfile        "Lower bound time series for flows from source / to sink"
    usesUpperProfile        "Upper bound time series for flows from source / to sink"
    usesFixedSum            "Fixed annual sum for flows from source / to sink"
    usesLowerSum            "Lower bound annual sum for flows from source / to sink"
    usesUpperSum            "Upper bound annual sum for flows from source / to sink"
    /;
table sourcesink_configIn(nodesData,years,sourcesink_techs,commodity,pc_sourcesink_config)
$ondelim
$if exist %gams.scrDir%/sourcesink_config.csv $include %gams.scrDir%/sourcesink_config.csv
$offdelim
$if not exist %gams.scrDir%/sourcesink_config.csv $log "No config for sources and sinks included"
;

* set check_aggrRelAbs(nodesModel,years,sourcesink_techs,commodity);
* check_aggrRelAbs(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
*     $(smin(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
*                     sourcesink_configIn(nodesData,yearsToCalc,sourcesink_techs,commodity,"rescaleProfile"))
*         <> smax(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
*                     sourcesink_configIn(nodesData,yearsToCalc,sourcesink_techs,commodity,"rescaleProfile")) )
*     = yes;
* 
* display check_aggrRelAbs
* abort$(sum(check_aggrRelAbs(nodesModel,years,sourcesink_techs,commodity), 1) > 0) "Core sourcesink: Aggregating relative and absolute profiles is not supported"

parameter sourcesink_config(nodesModel,years,sourcesink_techs,commodity,pc_sourcesink_config);
$batinclude %aggregateNodes% sourcesink_config(nodesModel,years,sourcesink_techs,commodity,pc_sourcesink_config) sourcesink_configIn(nodesData,years,sourcesink_techs,commodity,pc_sourcesink_config) smax
$batinclude %aggregateNodes% sourcesink_config(nodesModel,years,sourcesink_techs,commodity,"rescaleWeight") sourcesink_configIn(nodesData,years,sourcesink_techs,commodity,"rescaleWeight") sum


set pc_sourcesink_timeSeries 
    /
    fixed          "Fixed value for flows from source / to sink"
    lower          "Lower bound for flows from source / to sink"
    upper          "Upper bound for flows from source / to sink"
    /;
table sourcesink_timeSeriesLoad(nodesData,years,sourcesink_techs,commodity,pc_sourcesink_timeSeries,timeModel)
$ondelim
$if exist %gams.scrDir%/sourcesink_timeSeries.csv $include %gams.scrDir%/sourcesink_timeSeries.csv
$offdelim
$if not exist %gams.scrDir%/sourcesink_timeSeries.csv $log "No time series for sources and sinks included"
;

parameter sourcesink_timeSeriesIn(timeModel,nodesData,years,sourcesink_techs,commodity,pc_sourcesink_timeSeries);
option sourcesink_timeSeriesIn < sourcesink_timeSeriesLoad;


set pc_sourcesink_annualSum
    /
    fixed          "Fixed annual sum for flows from source / to sink"
    lower          "Lower bound annual sum for flows from source / to sink"
    upper          "Upper bound annual sum for flows from source / to sink"
    /;
table sourcesink_annualSumIn(nodesData,years,sourcesink_techs,commodity,pc_sourcesink_annualSum)
$ondelim
$if exist %gams.scrDir%/sourcesink_annualSum.csv $include %gams.scrDir%/sourcesink_annualSum.csv
$offdelim
$if not exist %gams.scrDir%/sourcesink_annualSum.csv $log "No annual sums for sources and sinks included"
;
parameter sourcesink_annualSum(nodesModel,years,sourcesink_techs,commodity,pc_sourcesink_annualSum);
$batinclude %aggregateNodes% sourcesink_annualSum(nodesModel,years,sourcesink_techs,commodity,pc_sourcesink_annualSum) sourcesink_annualSumIn(nodesData,years,sourcesink_techs,commodity,pc_sourcesink_annualSum) sum

$offEmpty
$onListing


* ==== aggregation of time series ====
set sourcesink_usedtimeSeries(nodesData,years,sourcesink_techs,commodity,pc_sourcesink_timeSeries);
option sourcesink_usedtimeSeries < sourcesink_timeSeriesIn
parameter sourcesink_timeSeries(timeModel,nodesModel,years,sourcesink_techs,commodity,pc_sourcesink_timeSeries);

* sum up absolute time series
sourcesink_timeSeries(timeModel,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity,pc_sourcesink_timeSeries)
    $( sum(nodesData$(aggregateNodesModel(nodesData,nodesModelToCalc) 
                        and sourcesink_usedtimeSeries(nodesData,yearsToCalc,sourcesink_techs,commodity,pc_sourcesink_timeSeries)), 1)
        and sourcesink_config(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity,"rescaleProfile") <> 1 )
    = sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
            sourcesink_timeSeriesIn(timeModel,nodesData,yearsToCalc,sourcesink_techs,commodity,pc_sourcesink_timeSeries));

* weighted average relative time series    
sourcesink_timeSeries(timeModel,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity,pc_sourcesink_timeSeries)
    $( sum(nodesData$(aggregateNodesModel(nodesData,nodesModelToCalc) 
                        and sourcesink_usedtimeSeries(nodesData,yearsToCalc,sourcesink_techs,commodity,pc_sourcesink_timeSeries)),
                sourcesink_config(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity,"rescaleWeight")) > 0
        and sourcesink_config(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity,"rescaleProfile") = 1 )
    = round(
    sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
            sourcesink_timeSeriesIn(timeModel,nodesData,yearsToCalc,sourcesink_techs,commodity,pc_sourcesink_timeSeries) 
            * sourcesink_config(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity,"rescaleWeight") )
    / sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
            sourcesink_config(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity,"rescaleWeight"))
    , 4 );


* ==== calculation of mappings ====

set sourcesink_enabled(nodesModel,years,sourcesink_techs,commodity);
option sourcesink_enabled < sourcesink_config;
sourcesink_enabled(nodesModel,years,sourcesink_techs,commodity)
    $( NOT nodesModelToCalc(nodesModel))
    = no;


* ==== declaration of variables ====

$ifthene.pipsUnitBound %pipsUnitBound%<inf
$log Core_sourcesink: Upper bound of %pipsUnitBound% active!

sourcesink_flow.up(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
    = %pipsUnitBound%;
sourcesink_flow.lo(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
    = - %pipsUnitBound%;
sourcesink_rescaleFactor.up(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
    = %pipsUnitBound%;

$endif.pipsUnitBound

sourcesink_rescaleFactor.fx(nodesModel,yearsToCalc,sourcesink_techs,commodity)
    $(sourcesink_config(nodesModel,yearsToCalc,sourcesink_techs,commodity,"rescaleProfile") <> 1)
    = 1;



* ==== declaration of equations ====

equations
Eq_sourcesink_useFixedProfile(timeModel,nodesModel,years,sourcesink_techs,commodity
    ) "Fixes the flows from sources / to sinks at each timestep"
Eq_sourcesink_useUpperProfile(timeModel,nodesModel,years,sourcesink_techs,commodity
    ) "Limits the upper bound from sources / to sinks at each timestep"
Eq_sourcesink_useLowerProfile(timeModel,nodesModel,years,sourcesink_techs,commodity
    ) "Limits the lower bound from sources / to sinks at each timestep"
Eq_sourcesink_useFixedSum(nodesModel,years,sourcesink_techs,commodity
    ) "Fixes the annual sum from sources / to sinks"
Eq_sourcesink_useLowerSum(nodesModel,years,sourcesink_techs,commodity
    ) "Limits the lower sum from sources / to sinks"
Eq_sourcesink_useUpperSum(nodesModel,years,sourcesink_techs,commodity
    ) "Limits the upper sum from sources / to sinks"
  ;


* ==== equation definition ====

Eq_sourcesink_useFixedProfile(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity)
        AND sourcesink_config(nodesModelSel,yearsSel,sourcesink_techs,commodity,"usesFixedProfile") = 1 ) 
    ..
    sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
    =e=
    sourcesink_rescaleFactor(nodesModelSel,yearsSel,sourcesink_techs,commodity)
    * sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity,"fixed")
    ;

Eq_sourcesink_useLowerProfile(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity)
        AND sourcesink_config(nodesModelSel,yearsSel,sourcesink_techs,commodity,"usesLowerProfile") = 1 
        AND sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity,"lower") > -INF )
    ..
    sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
    =g=
    sourcesink_rescaleFactor(nodesModelSel,yearsSel,sourcesink_techs,commodity)
    * sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity,"lower")
    ;

Eq_sourcesink_useUpperProfile(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity)
        AND sourcesink_config(nodesModelSel,yearsSel,sourcesink_techs,commodity,"usesUpperProfile") = 1 
        AND sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity,"upper") < INF )
    ..
    sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
    =l=
    sourcesink_rescaleFactor(nodesModelSel,yearsSel,sourcesink_techs,commodity)
    * sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity,"upper")
    ;
    
Eq_sourcesink_useFixedSum(nodesModelSel,yearsSel,sourcesink_techs,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity)
        AND sourcesink_config(nodesModelSel,yearsSel,sourcesink_techs,commodity,"usesFixedSum") = 1 )
    ..
    sum(timeModelSel,
        sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity))
    =e=
    sourcesink_annualSum(nodesModelSel,yearsSel,sourcesink_techs,commodity,"fixed")
    ;
    
Eq_sourcesink_useLowerSum(nodesModelSel,yearsSel,sourcesink_techs,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity)
        AND sourcesink_config(nodesModelSel,yearsSel,sourcesink_techs,commodity,"usesLowerSum") = 1
        AND sourcesink_annualSum(nodesModelSel,yearsSel,sourcesink_techs,commodity,"lower") > -INF )
    ..
    sum(timeModelSel,
        sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity))
    =g=
    sourcesink_annualSum(nodesModelSel,yearsSel,sourcesink_techs,commodity,"lower")
    ;

Eq_sourcesink_useUpperSum(nodesModelSel,yearsSel,sourcesink_techs,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity)
        AND sourcesink_config(nodesModelSel,yearsSel,sourcesink_techs,commodity,"usesUpperSum") = 1
        AND sourcesink_annualSum(nodesModelSel,yearsSel,sourcesink_techs,commodity,"upper") < INF )
    ..
    sum(timeModelSel,
        sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity))
    =l=
    sourcesink_annualSum(nodesModelSel,yearsSel,sourcesink_techs,commodity,"upper")
    ;
    
* ==== model definition ====

Model M_core_sourcesink
/
  Eq_sourcesink_useFixedProfile
  Eq_sourcesink_useLowerProfile
  Eq_sourcesink_useUpperProfile
  Eq_sourcesink_useFixedSum
  Eq_sourcesink_useLowerSum
  Eq_sourcesink_useUpperSum
/;


