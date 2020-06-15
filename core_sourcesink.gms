
* ==== declaration of variables ====

variables
  sourcesink_flow(timeModel,nodesModel,years,commodity
    ) "Flows from sources across the system border"
  ;


* ==== collect input data from future interface modules ====

set pc_sourcesink_config
    /
    scaleProfile            "Allows scaling of the profile types based on a variable"
    usesFixedProfile        "Fixed time series for flows from source / to sink"
    usesLowerProfile        "Lower bound time series for flows from source / to sink"
    usesUpperProfile        "Upper bound time series for flows from source / to sink"
    usesFixedSum            "Fixed annual sum for flows from source / to sink"
    usesLowerSum            "Lower bound annual sum for flows from source / to sink"
    usesUpperSum            "Upper bound annual sum for flows from source / to sink"
    /;
table sourcesink_config(nodesModel,years,commodity,pc_sourcesink_config)
$offlisting
$include %DATADIR%/sourcesink_config.dat
$onlisting

set pc_sourcesink_timeSeries 
    /
    fixed          "Fixed value for flows from source / to sink"
    lower          "Lower bound for flows from source / to sink"
    upper          "Upper bound for flows from source / to sink"
    /;
table sourcesink_timeSeries_x(nodesModel,years,commodity,pc_sourcesink_timeSeries,timeModel)
$offlisting
$include data_yssp/sourcesink_timeSeries.dat
$onlisting

parameter sourcesink_timeSeries(timeModel,nodesModel,years,commodity,pc_sourcesink_timeSeries);
option sourcesink_timeSeries < sourcesink_timeSeries_x;


set pc_sourcesink_annualSum
    /
    fixed          "Fixed annual sum for flows from source / to sink"
    lower          "Lower bound annual sum for flows from source / to sink"
    upper          "Upper bound annual sum for flows from source / to sink"
    /;
table sourcesink_annualSum(nodesModel,years,commodity,pc_sourcesink_annualSum)
$offlisting
$include %DATADIR%/sourcesink_annualSum.dat
$onlisting


* ==== calculation of mappings ====

parameter sourcesink_enabled(nodesModel,years,commodity);
option sourcesink_enabled < sourcesink_config;

* ==== declaration of variables ====



* ==== declaration of equations ====

equations
Eq_sourcesink_useFixedProfile(timeModel,nodesModel,years,commodity
    ) "Fixes the flows from sources / to sinks at each timestep"
Eq_sourcesink_useUpperProfile(timeModel,nodesModel,years,commodity
    ) "Limits the upper bound from sources / to sinks at each timestep"
Eq_sourcesink_useLowerProfile(timeModel,nodesModel,years,commodity
    ) "Limits the lower bound from sources / to sinks at each timestep"
Eq_sourcesink_useFixedSum(nodesModel,years,commodity
    ) "Fixes the annual sum from sources / to sinks"
Eq_sourcesink_useLowerSum(nodesModel,years,commodity
    ) "Limits the lower sum from sources / to sinks"
Eq_sourcesink_useUpperSum(nodesModel,years,commodity
    ) "Limits the upper sum from sources / to sinks"
  ;


* ==== equation definition ====

Eq_sourcesink_useFixedProfile(timeModelSel,nodesModelSel,yearsSel,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,commodity)
        AND sourcesink_config(nodesModelSel,yearsSel,commodity,"usesFixedProfile") = 1 ) 
    ..
    sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,commodity)
    =e=
    sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,commodity,"fixed")
    ;

Eq_sourcesink_useLowerProfile(timeModelSel,nodesModelSel,yearsSel,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,commodity)
        AND sourcesink_config(nodesModelSel,yearsSel,commodity,"usesLowerProfile") = 1 
        AND sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,commodity,"lower") > -INF )
    ..
    sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,commodity)
    =g=
    sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,commodity,"lower")
    ;

Eq_sourcesink_useUpperProfile(timeModelSel,nodesModelSel,yearsSel,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,commodity)
        AND sourcesink_config(nodesModelSel,yearsSel,commodity,"usesUpperProfile") = 1 
        AND sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,commodity,"upper") < INF )
    ..
    sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,commodity)
    =g=
    sourcesink_timeSeries(timeModelSel,nodesModelSel,yearsSel,commodity,"upper")
    ;
    
Eq_sourcesink_useFixedSum(nodesModelSel,yearsSel,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,commodity)
        AND sourcesink_config(nodesModelSel,yearsSel,commodity,"usesFixedSum") = 1 )
    ..
    sum(timeModelSel,
        sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,commodity))
    =e=
    sourcesink_annualSum(nodesModelSel,yearsSel,commodity,"fixed")
    ;
    
Eq_sourcesink_useLowerSum(nodesModelSel,yearsSel,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,commodity)
        AND sourcesink_config(nodesModelSel,yearsSel,commodity,"usesLowerSum") = 1
        AND sourcesink_annualSum(nodesModelSel,yearsSel,commodity,"lower") > -INF )
    ..
    sum(timeModelSel,
        sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,commodity))
    =g=
    sourcesink_annualSum(nodesModelSel,yearsSel,commodity,"lower")
    ;

Eq_sourcesink_useUpperSum(nodesModelSel,yearsSel,commodity)
    $( sourcesink_enabled(nodesModelSel,yearsSel,commodity)
        AND sourcesink_config(nodesModelSel,yearsSel,commodity,"usesUpperSum") = 1
        AND sourcesink_annualSum(nodesModelSel,yearsSel,commodity,"upper") < INF )
    ..
    sum(timeModelSel,
        sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,commodity))
    =l=
    sourcesink_annualSum(nodesModelSel,yearsSel,commodity,"upper")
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


