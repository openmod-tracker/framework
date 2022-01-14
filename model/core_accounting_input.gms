* ==== collect input data from future interface modules ====
$offListing
$onEmpty

set pc_accounting_converterUnits 
    /
    perUnitBuild        "Indicator coefficient per new unit"
    perUnitDecom        "Indicator coefficient per decommissioned unit"
    perUnitTotal        "Indicator coefficient per existing unit"
    useAnnuity          "Specify if the cost should be calculated as annuities instead of absolute cost"
    amorTime            "(Only required for annuity) The time used for the calculation of the annuity factors"
    interest            "(Only required for annuity) The interest rate used for the calculation of the annuity factors"
    /;
table accounting_converterUnits(indicator,converter_techs,vintage,pc_accounting_converterUnits)
$onDelim
$if exist %gams.scrDir%/accounting_converterunits.csv $include %gams.scrDir%/accounting_converterunits.csv
$offDelim
$if not exist %gams.scrDir%/accounting_converterunits.csv $log "No accounting for converter units included"
;


set pc_accounting_converterActivity 
    /
    perActivity         "Indicator coefficient per unit activity"
    /;
table accounting_converterActivity(indicator,converter_techs,vintage,activity,pc_accounting_converterActivity)
$onDelim
$if exist %gams.scrDir%/accounting_converteractivity.csv $include %gams.scrDir%/accounting_converteractivity.csv
$offDelim
$if not exist %gams.scrDir%/accounting_converteractivity.csv $log "No accounting for converter activities included"
;

set pc_accounting_converterStartup 
    /
    perStartup         "Indicator coefficient per unit startup"
    perRamp             "Indicator coefficient per unit ramping"
    perRampPos          "Indicator coefficient per unit positive ramping"
    perRampNeg          "Indicator coefficient per unit negative ramping"
    /;
table accounting_converterStartup(indicator,converter_techs,vintage,pc_accounting_converterStartup)
$onDelim
$if exist %gams.scrDir%/accounting_converterstartup.csv $include %gams.scrDir%/accounting_converterstartup.csv
$offDelim
$if not exist %gams.scrDir%/accounting_converterstartup.csv $log "No accounting for converter startups included"
;

display accounting_converterStartup;

set pc_accounting_storageUnits 
    /
    perUnitBuild        "Indicator coefficient per new unit"
    perUnitDecom        "Indicator coefficient per decommissioned unit"
    perUnitTotal        "Indicator coefficient per existing unit"
    useAnnuity          "Specify if the cost should be calculated as annuities instead of absolute cost"
    amorTime            "(Only required for annuity) The time used for the calculation of the annuity factors"
    interest            "(Only required for annuity) The interest rate used for the calculation of the annuity factors"
    /;
table accounting_storageUnits(indicator,storage_techs,vintage,pc_accounting_storageUnits)
$onDelim
$if exist %gams.scrDir%/accounting_storageunits.csv $include %gams.scrDir%/accounting_storageunits.csv
$offDelim
$if not exist %gams.scrDir%/accounting_storageunits.csv $log "No accounting for storage units included"
;


set pc_accounting_transportLines 
    /
    perLineBuild        "Indicator coefficient per new line"
    perLineDecom        "Indicator coefficient per decommissioned line"
    perLineTotal        "Indicator coefficient per existing line"
    perFlow             "Indicator coefficient per flow on a line independent of direction"
    perFlowAlong        "Indicator coefficient per flow along the direction of the line"
    perFlowAgainst      "Indicator coefficient per flow against the direction of the line"
    useAnnuity          "Specify if the cost should be calculated as annuities instead of absolute cost"
    amorTime            "(Only required for annuity) The time used for the calculation of the annuity factors"
    interest            "(Only required for annuity) The interest rate used for the calculation of the annuity factors"
    /;
table accounting_transportLines(indicator,transport_techs,vintage,pc_accounting_transportLines)
$onDelim
$if exist %gams.scrDir%/accounting_transportlines.csv $include %gams.scrDir%/accounting_transportlines.csv
$offDelim
$if not exist %gams.scrDir%/accounting_transportlines.csv $log "No accounting for transport lines included"
;


set pc_accounting_transportDistance 
    /
    perDistanceBuild    "Indicator coefficient per new line times distance"
    perDistanceDecom    "Indicator coefficient per decommissioned line times distance"
    perDistanceTotal    "Indicator coefficient per existing line times distance"
    perFlow             "Indicator coefficient per flow times distance on a line independent of direction"
    perFlowAlong        "Indicator coefficient per flow times distance along the direction of the line"
    perFlowAgainst      "Indicator coefficient per flow times distance against the direction of the line"
    useAnnuity          "Specify if the cost should be calculated as annuities instead of absolute cost"
    amorTime            "(Only required for annuity) The time used for the calculation of the annuity factors"
    interest            "(Only required for annuity) The interest rate used for the calculation of the annuity factors"
    /;
table accounting_transportDistance(indicator,transport_techs,vintage,distanceType,pc_accounting_transportDistance)
$onDelim
$if exist %gams.scrDir%/accounting_transportdistance.csv $include %gams.scrDir%/accounting_transportdistance.csv
$offDelim
$if not exist %gams.scrDir%/accounting_transportdistance.csv $log "No accounting for transport distances included"
;


set pc_accounting_sourcesinkFlow 
    /
    perFlow             "Indicator coefficient per commodity flow across system borders"
    perPeak             "Indicator coefficient per peak (only applied to rescalable profiles)"
    /;
table accounting_sourcesinkFlow(indicator,years,sourcesink_techs,commodity,pc_accounting_sourcesinkFlow)
$onDelim
$if exist %gams.scrDir%/accounting_sourcesinkflow.csv $include %gams.scrDir%/accounting_sourcesinkflow.csv
$offDelim
$if not exist %gams.scrDir%/accounting_sourcesinkflow.csv $log "No accounting for sourcesink flows included"
;


set pc_accounting_perIndicator
    /
    perIndicator        "Indicator coefficient per indicator used for endpoint indicators"
    /;
table accounting_perIndicator(indicator,indicator,accYears,pc_accounting_perIndicator)
$onDelim
$if exist %gams.scrDir%/accounting_perindicator.csv $include %gams.scrDir%/accounting_perindicator.csv
$offDelim
$if not exist %gams.scrDir%/accounting_perindicator.csv $log "No accounting for indicator based indicators included"
;


set pc_accounting_indicatorBounds
    /
    obj                 "Set the indicator to be the objective value, -1 for minimization, 1 for maximization"
    isVariable          "Allows to declare an indicator as a free variable instead of an indirect variable"
    useFixed            "Use a fixed value for the indicator"
    fixedValue          "Value to be fixed for the indicator"
    useLower            "Use a lower bound for the indicator"
    lowerValue          "Value of the lower bound for the indicator"
    useUpper            "Use an upper bound for the indicator"
    upperValue          "Value of the upper bound for the indicator"
    discount            "The social dicount rate for the indicator"
    integral            "If enabled, the indicator will be also be accounted for the years between the year slices"
    endyear             "(Only required for integral indicators) The number of years used for the last year slice or perpetuity" 
    /;
table accounting_indicatorBoundsIn(accNodesData,accYears,indicator,pc_accounting_indicatorBounds)
$onDelim
$if exist %gams.scrDir%/accounting_indicatorbounds.csv $include %gams.scrDir%/accounting_indicatorbounds.csv
$offDelim
$if not exist %gams.scrDir%/accounting_indicatorbounds.csv $log "No bounds for indicator included - no objective function set!"
;

parameter accounting_indicatorBounds(accNodesModel,accYears,indicator,pc_accounting_indicatorBounds);
* TODO: separate between sums and smax for bool values

accounting_indicatorBounds(accNodesModel,accYears,indicator,pc_accounting_indicatorBounds)
    = sum (accNodesData$sameas(accNodesModel,accNodesData), 
        accounting_indicatorBoundsIn(accNodesData,accYears,indicator,pc_accounting_indicatorBounds));

accounting_indicatorBounds(accNodesModel,accYears,indicator,pc_accounting_indicatorBounds)
    $( sum (nodesModel$sameas(accNodesModel,nodesModel), 1) > 0) 
    = sum ((accNodesData,nodesData,nodesModel)
            $(aggregateNodesModel(nodesData,nodesModel) and sameas(accNodesModel,nodesModel) and sameas(accNodesData,nodesData)), 
        accounting_indicatorBoundsIn(accNodesData,accYears,indicator,pc_accounting_indicatorBounds));


set pc_accounting_indicatorBounds_links
    /
    useFixed            "Use a fixed value for the indicator"
    fixedValue          "Value to be fixed for the indicator"
    useLower            "Use a lower bound for the indicator"
    lowerValue          "Value of the lower bound for the indicator"
    useUpper            "Use an upper bound for the indicator"
    upperValue          "Value of the upper bound for the indicator"
    /;
table accounting_indicatorBounds_linksIn(linksData,years,indicator,pc_accounting_indicatorBounds_links)
$onDelim
$if exist %gams.scrDir%/accounting_indicatorbounds_links.csv $include %gams.scrDir%/accounting_indicatorbounds_links.csv
$offDelim
$if not exist %gams.scrDir%/accounting_indicatorbounds_links.csv $log "No bounds for indicator per links included"
;

parameter accounting_indicatorBounds_links(linksModel,years,indicator,pc_accounting_indicatorBounds_links);
accounting_indicatorBounds_links(linksModel,yearsToCalc,indicator,pc_accounting_indicatorBounds_links)
    = sum(linksData$links_aggregate(linksModel,linksData),
            accounting_indicatorBounds_linksIn(linksData,yearsToCalc,indicator,pc_accounting_indicatorBounds_links));
$offEmpty
$onListing


* Make sure all required indicators end up in the model
set activeIndicators(accNodesModel,accYears,indicator);
activeIndicators(accNodesModel,accYears,indicator)
   $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj") <> 0 
      or accounting_indicatorBounds(accNodesModel,accYears,indicator,"useFixed") <> 0
      or accounting_indicatorBounds(accNodesModel,accYears,indicator,"useLower") <> 0
      or accounting_indicatorBounds(accNodesModel,accYears,indicator,"useUpper") <> 0 )
   = yes;
   
set activeIndicators_links(linksModel,years,indicator);
activeIndicators_links(linksModelToCalc,yearsToCalc,indicator)
   $(accounting_indicatorBounds_links(linksModelToCalc,yearsToCalc,indicator,"useFixed") <> 0
      or accounting_indicatorBounds_links(linksModelToCalc,yearsToCalc,indicator,"useLower") <> 0
      or accounting_indicatorBounds_links(linksModelToCalc,yearsToCalc,indicator,"useUpper") <> 0 )
   = yes;

set variableIndicators(accNodesModel,accYears,indicator);
variableIndicators(accNodesModel,accYears,indicator)
   $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj") = 0 
      and accounting_indicatorBounds(accNodesModel,accYears,indicator,"isVariable"))
   = yes;


* resolve the years and nodes mappings
activeIndicators(accNodesModel,accYears,indicator)
    $( sum((accNodesModel_a, accYears_a)
            $(map_accRegions(accNodesModel,accNodesModel_a)
                and map_accYears(accYears,accYears_a)
                and activeIndicators(accNodesModel_a,accYears_a,indicator)), 1)
     + sum((accNodesModel_a, yearsToCalc)
            $(map_accRegions(accNodesModel,accNodesModel_a)
                and sameas(accYears,yearsToCalc)
                and activeIndicators(accNodesModel_a,accYears,indicator)), 1)
     + sum((nodesModelToCalc,accYears_a)
            $(map_accYears(accYears,accYears_a)
                and sameas(accNodesModel,nodesModelToCalc)
                and activeIndicators(accNodesModel,accYears_a,indicator)), 1) )
    = yes;


* resolve the indicator mappings for modelYears and modelNodes only
scalar numIndicators_pre / 0 /;
scalar numIndicators_post / 1 /;

while ( numIndicators_pre < numIndicators_post,
    numIndicators_pre = sum(activeIndicators(accNodesModel,accYears,indicator), 1);

    activeIndicators(accNodesModel,accYears,indicator)
        $( sum(indicator_a
                $( accounting_perIndicator(indicator_a,indicator,accYears,"perIndicator") <> 0
                    and activeIndicators(accNodesModel,accYears,indicator_a)), 1)        
            and sum(nodesModelToCalc$sameas(accNodesModel, nodesModelToCalc), 1)
            and sum(yearsToCalc$sameas(accYears, yearsToCalc), 1) )
        = yes;

    numIndicators_post = sum(activeIndicators(accNodesModel,accYears,indicator), 1);
);


* Check if the objective value and optimization sense is set correctly
scalar opti_values, opti_sense;
opti_values = sum((accNodesModel,accYears,indicator)$(accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj") <> 0), 1);
opti_sense = sum((accNodesModel,accYears,indicator), accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj"));
abort$(opti_values < 1)
    "Core_Accounting: No indicator specified as objective value"
abort$(opti_values > 1)
    "Core_Accounting: Too many indicators specified as objective value"
abort$(opti_sense <> -1 and opti_sense <> 1)
    "Core_Accounting: Optimization sense has to be either -1 or 1"
