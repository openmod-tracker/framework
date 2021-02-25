
* ==== declaration of variables ====

variables
  sourcesink_flow(timeModel,nodesModel,years,sourcesink_techs,commodity
    ) "Flows from sources across the system border"
;


* ==== collect input data from future interface modules ====
$offListing
$onEmpty

set pc_sourcesink_config
    /
    usesFixedProfile        "Fixed time series for flows from source / to sink"
    usesLowerProfile        "Lower bound time series for flows from source / to sink"
    usesUpperProfile        "Upper bound time series for flows from source / to sink"
    usesFixedSum            "Fixed annual sum for flows from source / to sink"
    usesLowerSum            "Lower bound annual sum for flows from source / to sink"
    usesUpperSum            "Upper bound annual sum for flows from source / to sink"
    /;
table sourcesink_configIn(nodesData,years,sourcesink_techs,commodity,pc_sourcesink_config)
$onDelim
$if exist %gams.scrDir%/sourcesink_config.csv $include %gams.scrDir%/sourcesink_config.csv
$offDelim
$if not exist %gams.scrDir%/sourcesink_config.csv $log "No config for sources and sinks included"
;

parameter sourcesink_config(nodesModel,years,sourcesink_techs,commodity,pc_sourcesink_config);
$batinclude %aggregateNodes% sourcesink_config(nodesModel,years,sourcesink_techs,commodity,pc_sourcesink_config) sourcesink_configIn(nodesData,years,sourcesink_techs,commodity,pc_sourcesink_config) smax


set pc_sourcesink_timeSeries 
    /
    fixed          "Fixed value for flows from source / to sink"
    lower          "Lower bound for flows from source / to sink"
    upper          "Upper bound for flows from source / to sink"
    /;
table sourcesink_timeSeriesLoad(nodesData,years,sourcesink_techs,commodity,pc_sourcesink_timeSeries,timeModel)
$onDelim
$if exist %gams.scrDir%/sourcesink_timeSeries.csv $include %gams.scrDir%/sourcesink_timeSeries.csv
$offDelim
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
$onDelim
$if exist %gams.scrDir%/sourcesink_annualSum.csv $include %gams.scrDir%/sourcesink_annualSum.csv
$offDelim
$if not exist %gams.scrDir%/sourcesink_annualSum.csv $log "No annual sums for sources and sinks included"
;
parameter sourcesink_annualSum(nodesModel,years,sourcesink_techs,commodity,pc_sourcesink_annualSum);
$batinclude %aggregateNodes% sourcesink_annualSum(nodesModel,years,sourcesink_techs,commodity,pc_sourcesink_annualSum) sourcesink_annualSumIn(nodesData,years,sourcesink_techs,commodity,pc_sourcesink_annualSum) sum

$offEmpty
$onListing


* ==== aggregation of time series ====
set sourcesink_usesTimeSeriesIn(nodesData,years,sourcesink_techs,commodity,pc_sourcesink_timeSeries);
option sourcesink_usesTimeSeriesIn < sourcesink_timeSeriesIn

set sourcesink_usesTimeSeries(nodesModel,years,sourcesink_techs,commodity,pc_sourcesink_timeSeries);
sourcesink_usesTimeSeries(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity,pc_sourcesink_timeSeries)
    $sum(nodesData$(aggregateNodesModel(nodesData,nodesModelToCalc) 
                        and sourcesink_usesTimeSeriesIn(nodesData,yearsToCalc,sourcesink_techs,commodity,pc_sourcesink_timeSeries)), 1)
    = yes;

set sourcesink_enabled(nodesModel,years,sourcesink_techs,commodity);
option sourcesink_enabled < sourcesink_usesTimeSeries;


* sum up absolute time series
parameter sourcesink_timeSeries(timeModel,nodesModel,years,sourcesink_techs,commodity,pc_sourcesink_timeSeries);
sourcesink_timeSeries(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity,pc_sourcesink_timeSeries)
    $( sum(nodesData$(aggregateNodesModel(nodesData,nodesModelToCalc) 
                        and sourcesink_usesTimeSeriesIn(nodesData,yearsToCalc,sourcesink_techs,commodity,pc_sourcesink_timeSeries)), 1))
    = sum(nodesData$aggregateNodesModel(nodesData,nodesModelToCalc), 
            sourcesink_timeSeriesIn(timeModelToCalc,nodesData,yearsToCalc,sourcesink_techs,commodity,pc_sourcesink_timeSeries));


* ==== declaration of variables ====

$ifthene.pipsUnitBound %pipsUnitBound%<inf
$log Core_sourcesink: Upper bound of %pipsUnitBound% active!

sourcesink_flow.up(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
    = %pipsUnitBound%;
sourcesink_flow.lo(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
    = - %pipsUnitBound%;

$endif.pipsUnitBound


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
        and sourcesink_config(nodesModelSel,yearsSel,sourcesink_techs,commodity,"usesFixedProfile") = 1 ) 
    ..
    sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
    =e=
    sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity,"fixed")
    ;

Eq_sourcesink_useLowerProfile(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity)
        and sourcesink_config(nodesModelSel,yearsSel,sourcesink_techs,commodity,"usesLowerProfile") = 1 
        and sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity,"lower") > -INF )
    ..
    sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
    =g=
    sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity,"lower")
    ;

Eq_sourcesink_useUpperProfile(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity)
        and sourcesink_config(nodesModelSel,yearsSel,sourcesink_techs,commodity,"usesUpperProfile") = 1 
        and sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity,"upper") < INF )
    ..
    sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
    =l=
    sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity,"upper")
    ;
    
Eq_sourcesink_useFixedSum(nodesModelSel,yearsSel,sourcesink_techs,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity)
        and sourcesink_config(nodesModelSel,yearsSel,sourcesink_techs,commodity,"usesFixedSum") = 1 )
    ..
    sum(timeModelSel,
        sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity))
    =e=
    sourcesink_annualSum(nodesModelSel,yearsSel,sourcesink_techs,commodity,"fixed")
    ;
    
Eq_sourcesink_useLowerSum(nodesModelSel,yearsSel,sourcesink_techs,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity)
        and sourcesink_config(nodesModelSel,yearsSel,sourcesink_techs,commodity,"usesLowerSum") = 1
        and sourcesink_annualSum(nodesModelSel,yearsSel,sourcesink_techs,commodity,"lower") > -INF )
    ..
    sum(timeModelSel,
        sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity))
    =g=
    sourcesink_annualSum(nodesModelSel,yearsSel,sourcesink_techs,commodity,"lower")
    ;

Eq_sourcesink_useUpperSum(nodesModelSel,yearsSel,sourcesink_techs,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity)
        and sourcesink_config(nodesModelSel,yearsSel,sourcesink_techs,commodity,"usesUpperSum") = 1
        and sourcesink_annualSum(nodesModelSel,yearsSel,sourcesink_techs,commodity,"upper") < INF )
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


