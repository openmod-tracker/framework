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
table accounting_converterUnitsIn(indicator,accNodesData,converter_techs,vintage,pc_accounting_converterUnits)
$onDelim
$if exist %gams.scrDir%/accounting_converterunits.csv $include %gams.scrDir%/accounting_converterunits.csv
$offDelim
$if not exist %gams.scrDir%/accounting_converterunits.csv $log "No accounting for converter units included"
;

set pc_accounting_converterActivity
    /
    perActivity         "Indicator coefficient per unit activity"
    /;
table accounting_converterActivityIn(indicator,accNodesData,converter_techs,vintage,activity,pc_accounting_converterActivity)
$onDelim
$if exist %gams.scrDir%/accounting_converteractivity.csv $include %gams.scrDir%/accounting_converteractivity.csv
$offDelim
$if not exist %gams.scrDir%/accounting_converteractivity.csv $log "No accounting for converter activities included"
;

set pc_accounting_converterStartup 
    /
    perStartup          "Indicator coefficient per unit startup"
    perRamp             "Indicator coefficient per unit ramping"
    perRampPos          "Indicator coefficient per unit positive ramping"
    perRampNeg          "Indicator coefficient per unit negative ramping"
    /;
table accounting_converterStartupIn(indicator,accNodesData,converter_techs,vintage,pc_accounting_converterStartup)
$onDelim
$if exist %gams.scrDir%/accounting_converterstartup.csv $include %gams.scrDir%/accounting_converterstartup.csv
$offDelim
$if not exist %gams.scrDir%/accounting_converterstartup.csv $log "No accounting for converter startups included"
;

set pc_accounting_storageUnits 
    /
    perUnitBuild        "Indicator coefficient per new unit"
    perUnitDecom        "Indicator coefficient per decommissioned unit"
    perUnitTotal        "Indicator coefficient per existing unit"
    useAnnuity          "Specify if the cost should be calculated as annuities instead of absolute cost"
    amorTime            "(Only required for annuity) The time used for the calculation of the annuity factors"
    interest            "(Only required for annuity) The interest rate used for the calculation of the annuity factors"
    /;
table accounting_storageUnitsIn(indicator,accNodesData,storage_techs,vintage,pc_accounting_storageUnits)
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
table accounting_transportLinesIn(indicator,accLinksData,transport_techs,vintage,pc_accounting_transportLines)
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
table accounting_transportDistanceIn(indicator,accLinksData,transport_techs,vintage,distanceType,pc_accounting_transportDistance)
$onDelim
$if exist %gams.scrDir%/accounting_transportdistance.csv $include %gams.scrDir%/accounting_transportdistance.csv
$offDelim
$if not exist %gams.scrDir%/accounting_transportdistance.csv $log "No accounting for transport distances included"
;

set pc_accounting_sourcesinkFlow 
    /
    perFlow             "Indicator coefficient per commodity flow across system boundaries"
    perPeak             "Indicator coefficient per peak (only applied to rescalable profiles)"
    /;
table accounting_sourcesinkFlowIn(indicator,accNodesData,years,sourcesink_techs,commodity,pc_accounting_sourcesinkFlow)
$onDelim
$if exist %gams.scrDir%/accounting_sourcesinkflow.csv $include %gams.scrDir%/accounting_sourcesinkflow.csv
$offDelim
$if not exist %gams.scrDir%/accounting_sourcesinkflow.csv $log "No accounting for sourcesink flows included"
;

set pc_accounting_perIndicator
    /
    perIndicator        "Indicator coefficient per indicator used for endpoint indicators"
    /;
table accounting_perIndicatorIn(indicator,indicator,accNodesData,accYears,pc_accounting_perIndicator)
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
    discount            "The social discount rate for the indicator"
    integral            "If enabled, the indicator will also be accounted for the years between the year slices"
    endyear             "(Only required for integral indicators) The number of years used for the last year slice or perpetuity" 
    mga                 "Set the indicator to a MGA distance to be maximized"
    /;
table accounting_indicatorBoundsIn(accNodesData,accYears,indicator,pc_accounting_indicatorBounds)
$onDelim
$if exist %gams.scrDir%/accounting_indicatorbounds.csv $include %gams.scrDir%/accounting_indicatorbounds.csv
$offDelim
$if not exist %gams.scrDir%/accounting_indicatorbounds.csv $log "No bounds for indicator included - no objective function set!"
;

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
$offEmpty
$onListing

* Aggregate accounting parameters
$batinclude %aggregateAccountingMean% accounting_converterUnits indicator nodes converter_techs,vintage 1
$batinclude %aggregateAccountingMean% accounting_converterActivity indicator nodes converter_techs,vintage,activity 0
$batinclude %aggregateAccountingMean% accounting_converterStartup indicator nodes converter_techs,vintage 0
$batinclude %aggregateAccountingMean% accounting_storageUnits indicator nodes storage_techs,vintage 1
$batinclude %aggregateAccountingMean% accounting_transportLines indicator links transport_techs,vintage 1
$batinclude %aggregateAccountingMean% accounting_transportDistance indicator links transport_techs,vintage,distanceType 1
$batinclude %aggregateAccountingMean% accounting_sourcesinkFlow indicator nodes years,sourcesink_techs,commodity 0

parameter accounting_indicatorBounds_links(linksModel,years,indicator,pc_accounting_indicatorBounds_links);
accounting_indicatorBounds_links(linksModelToCalc,yearsToCalc,indicator,pc_accounting_indicatorBounds_links)
    = sum((linksData)$sameas(linksModelToCalc,linksData),
            accounting_indicatorBounds_linksIn(linksData,yearsToCalc,indicator,pc_accounting_indicatorBounds_links));

accounting_indicatorBounds_links(linksModelToCalc,yearsToCalc,indicator,pc_accounting_indicatorBounds_links)
    = sum((linksData)$links_aggregate(linksModelToCalc,linksData),
            accounting_indicatorBounds_linksIn(linksData,yearsToCalc,indicator,pc_accounting_indicatorBounds_links));

parameter accounting_indicatorBounds(accNodesModel,accYears,indicator,pc_accounting_indicatorBounds);
accounting_indicatorBounds(accNodesModel,accYears,indicator,pc_accounting_indicatorBounds)
    = sum (accNodesData$sameas(accNodesModel,accNodesData), 
        accounting_indicatorBoundsIn(accNodesData,accYears,indicator,pc_accounting_indicatorBounds));

accounting_indicatorBounds(accNodesModel,accYears,indicator,pc_accounting_indicatorBounds)
    $(sum (nodesModel$sameas(accNodesModel,nodesModel), 1) > 0)
    = sum ((accNodesData,nodesData,nodesModel)
            $(aggregateNodesModel(nodesData,nodesModel) and sameas(accNodesModel,nodesModel) and sameas(accNodesData,nodesData)), 
        accounting_indicatorBoundsIn(accNodesData,accYears,indicator,pc_accounting_indicatorBounds));

set accounting_perIndicatorNonzero(indicator,indicator_a,accNodesData,accYears);
accounting_perIndicatorNonzero(indicator,indicator_a,accNodesData,accYears)
    $sum(pc_accounting_perIndicator$accounting_perIndicatorIn(indicator,indicator_a,accNodesData,accYears,pc_accounting_perIndicator), 1)
    = yes;

parameter accounting_perIndicatorAgg(indicator,indicator_a,nodesModel,accYears,pc_accounting_perIndicator);
accounting_perIndicatorAgg(indicator,indicator_a,nodesModel,accYears,pc_accounting_perIndicator)
    $sum((nodesData,accnodesData)
            $(aggregatenodesModel(nodesData,nodesModel) and sameas(nodesData,accnodesData)
                and accounting_perIndicatorNonzero(indicator,indicator_a,accnodesData,accYears)), 1)
    = sum((nodesData,accnodesData)
            $(aggregatenodesModel(nodesData,nodesModel) and sameas(nodesData,accnodesData)
                and accounting_perIndicatorNonzero(indicator,indicator_a,accnodesData,accYears)),
        accounting_perIndicatorIn(indicator,indicator_a,accnodesData,accYears,pc_accounting_perIndicator))
    / sum((nodesData,accnodesData)
            $(aggregatenodesModel(nodesData,nodesModel) and sameas(nodesData,accnodesData)
                and accounting_perIndicatorNonzero(indicator,indicator_a,accnodesData,accYears)),
        1);

parameter accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,pc_accounting_perIndicator);

loop(accNodes,
* accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,pc_accounting_perIndicator)
*     $(sum(accNodesData$(sameas(accNodes,accNodesData)),
*             accounting_perIndicatorIn(indicator,indicator_a,accNodesData,"horizon",pc_accounting_perIndicator))
*         and map_accNodes(accNodesModel,accNodes)
*         and not sum((accNodesModel_a,accYears_a)$accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator_a,"isVariable"), 1))
*     = sum(accNodesData$(sameas(accNodes,accNodesData)),
*             accounting_perIndicatorIn(indicator,indicator_a,accNodesData,"horizon",pc_accounting_perIndicator));

accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,pc_accounting_perIndicator)
    $(sum(accNodesData$(sameas(accNodes,accNodesData)),
            accounting_perIndicatorIn(indicator,indicator_a,accNodesData,"horizon",pc_accounting_perIndicator))
        and map_accNodes(accNodesModel,accNodes)
*         and accounting_indicatorBounds(accNodesModel,accYears,indicator_a,"isVariable"))
            )
    = sum(accNodesData$(sameas(accNodes,accNodesData)),
            accounting_perIndicatorIn(indicator,indicator_a,accNodesData,"horizon",pc_accounting_perIndicator));
);

loop(accNodes,
* accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,pc_accounting_perIndicator)
*     $(sum(accNodesData$(sameas(accNodes,accNodesData)),
*             accounting_perIndicatorIn(indicator,indicator_a,accNodesData,accYears,pc_accounting_perIndicator))
*         and map_accNodes(accNodesModel,accNodes)
*         and not sum((accNodesModel_a,accYears_a)$accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator_a,"isVariable"), 1)
*         and not sameas(accYears, "horizon"))
*     = sum(accNodesData$(sameas(accNodes,accNodesData)),
*             accounting_perIndicatorIn(indicator,indicator_a,accNodesData,accYears,pc_accounting_perIndicator));

accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,pc_accounting_perIndicator)
    $(sum(accNodesData$(sameas(accNodes,accNodesData)),
            accounting_perIndicatorIn(indicator,indicator_a,accNodesData,accYears,pc_accounting_perIndicator))
        and map_accNodes(accNodesModel,accNodes)
*         and accounting_indicatorBounds(accNodesModel,accYears,indicator,"isVariable")
        and not sameas(accYears, "horizon"))
    = sum(accNodesData$(sameas(accNodes,accNodesData)),
            accounting_perIndicatorIn(indicator,indicator_a,accNodesData,accYears,pc_accounting_perIndicator));
);

* accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,pc_accounting_perIndicator)
*     $sum(nodesModel$(accounting_perIndicatorAgg(indicator,indicator_a,nodesModel,"horizon",pc_accounting_perIndicator)
*         and not sum((accNodesModel_a,accYears_a)$accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator_a,"isVariable"), 1)
*         and sameas(accNodesModel,nodesModel)), 1)
*     = sum(nodesModel$sameas(accNodesModel,nodesModel),
*         accounting_perIndicatorAgg(indicator,indicator_a,nodesModel,"horizon",pc_accounting_perIndicator));
* 
accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,pc_accounting_perIndicator)
    $sum(nodesModel$(accounting_perIndicatorAgg(indicator,indicator_a,nodesModel,"horizon",pc_accounting_perIndicator)
*         and accounting_indicatorBounds(accNodesModel,accYears,indicator_a,"isVariable")
        and sameas(accNodesModel,nodesModel)), 1)
    = sum(nodesModel$sameas(accNodesModel,nodesModel),
        accounting_perIndicatorAgg(indicator,indicator_a,nodesModel,"horizon",pc_accounting_perIndicator));

* accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,pc_accounting_perIndicator)
*     $sum(nodesModel$(accounting_perIndicatorAgg(indicator,indicator_a,nodesModel,accYears,pc_accounting_perIndicator)
*         and not sum((accNodesModel_a,accYears_a)$accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator_a,"isVariable"), 1)
*         and sameas(accNodesModel,nodesModel) and not sameas(accYears, "horizon")), 1)
*     = sum(nodesModel$sameas(accNodesModel,nodesModel),
*         accounting_perIndicatorAgg(indicator,indicator_a,nodesModel,accYears,pc_accounting_perIndicator));
        
accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,pc_accounting_perIndicator)
    $sum(nodesModel$(accounting_perIndicatorAgg(indicator,indicator_a,nodesModel,accYears,pc_accounting_perIndicator)
*         and accounting_indicatorBounds(accNodesModel,accYears,indicator_a,"isVariable")
        and sameas(accNodesModel,nodesModel) and not sameas(accYears, "horizon")), 1)
    = sum(nodesModel$sameas(accNodesModel,nodesModel),
        accounting_perIndicatorAgg(indicator,indicator_a,nodesModel,accYears,pc_accounting_perIndicator));

accounting_perIndicator(indicator,indicator_a,accNodes,accYears,pc_accounting_perIndicator)
    $(accounting_perIndicator(indicator,indicator_a,accNodes,accYears,pc_accounting_perIndicator)
        and not accounting_indicatorBounds(accNodes,accYears,indicator_a,"isVariable")) = 0;

accounting_perIndicator(indicator,indicator_a,accNodesModel,"horizon",pc_accounting_perIndicator)
    $(accounting_perIndicator(indicator,indicator_a,accNodesModel,"horizon",pc_accounting_perIndicator)
        and not accounting_indicatorBounds(accNodesModel,"horizon",indicator_a,"isVariable")) = 0;


* Make sure all required indicators end up in the model
set activeIndicators(accNodesModel,accYears,indicator);
activeIndicators(accNodesModel,accYears,indicator)
   $((accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj") <> 0 
$iftheni.mga %method%==mga
      or accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga") <> 0
$endif.mga
      or accounting_indicatorBounds(accNodesModel,accYears,indicator,"useFixed") <> 0
      or accounting_indicatorBounds(accNodesModel,accYears,indicator,"useLower") <> 0
      or accounting_indicatorBounds(accNodesModel,accYears,indicator,"useUpper") <> 0 )
        and not accounting_indicatorBounds(accNodesModel,accYears,indicator,"isVariable"))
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

* Calculate length of years and discount rates per indicator
parameter yearFactor(accNodesModel,accYears,indicator,accYears);
yearFactor(accNodesModel,accYears,indicator,accYears_a)
    $(map_accYears(accYears_a,accYears)
        and sum(yearsToCalc$(sameas(yearsToCalc,accYears_a)), 1))
    = 1;

yearFactor(accNodesModel,accYears,indicator,accYears_a)
    $(map_accYears(accYears_a,accYears)
        and sum(yearsToCalc$(sameas(yearsToCalc,accYears_a)), 1)
        and accounting_indicatorBounds(accNodesModel,accYears,indicator,"integral"))
    = sum(yearsToCalc$sameas(accYears_a,yearsToCalc), yearsLen(yearsToCalc));

yearFactor(accNodesModel,accYears,indicator,accYears_a)
    $(map_accYears(accYears_a,accYears)
        and sum(yearsToCalc$(sameas(yearsToCalc,accYears_a)), 1)
        and accounting_indicatorBounds(accNodesModel,accYears,indicator,"integral")
        and accounting_indicatorBounds(accNodesModel,accYears,indicator,"endyear")
        and yearFactor(accNodesModel,accYears,indicator,accYears_a) = inf)
    = accounting_indicatorBounds(accNodesModel,accYears,indicator,"endyear");

yearFactor(accNodesModel,accYears,indicator,accYears_a)
    $(map_accYears(accYears_a,accYears)
        and sum(yearsToCalc$(sameas(yearsToCalc,accYears_a)), 1)
        and accounting_indicatorBounds(accNodesModel,accYears,indicator,"integral")
        and accounting_indicatorBounds(accNodesModel,accYears,indicator,"discount"))
    = yearFactor(accNodesModel,accYears,indicator,accYears_a)
        * (1 - accounting_indicatorBounds(accNodesModel,accYears,indicator,"discount"))
                ** (accYears_a.val - smin(yearsToCalc, yearsToCalc.val));


* ==== calculate compound indicators for the optimization ====
scalar compIndicators_pre;
scalar compIndicators_post;

parameter compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a);
compoundIndicators(accNodesModel,accYears,indicator,accNodesModel,accYears,indicator)
    $activeIndicators(accNodesModel,accYears,indicator) = 1;

set compoundIndicators_act(accNodesModel,accYears,indicator);
option compoundIndicators_act < compoundIndicators;

parameter compoundIndicatorsExt(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a,accNodesModel_aa,accYears_aa,indicator_aa);
parameter compoundIndicatorsExt_r(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa,accNodesModel_a,accYears_a,indicator_a);
compoundIndicatorsExt(accNodesModel,accYears,indicator,accNodesModel,accYears,indicator,accNodesModel,accYears,indicator)
    $compoundIndicators_act(accNodesModel,accYears,indicator) = 1;

compIndicators_pre = 0;
compIndicators_post = 1;

option sparseval = 1;
while(compIndicators_pre < compIndicators_post,
    compIndicators_pre = sum((accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        $compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a), 1);

    compoundIndicatorsExt(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a,accNodesModel_aa,accYears_aa,indicator_aa)
        $(compoundIndicators_act(accNodesModel,accYears,indicator)
            and compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
            and not accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator_a,"isVariable")
            and map_accNodes(accNodesModel_aa,accNodesModel_a)
            and map_accYears(accYears_aa,accYears_a))
        = compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
            * accounting_perIndicator(indicator_a,indicator_aa,accNodesModel_aa,accYears_aa,"perIndicator");

    option compoundIndicatorsExt_r < compoundIndicatorsExt;

    compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa)
        $(compoundIndicators_act(accNodesModel,accYears,indicator)
            and sum((accNodesModel_a,accYears_a,indicator_a)
                    $compoundIndicatorsExt_r(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa,accNodesModel_a,accYears_a,indicator_a), 1))
        = sum((accNodesModel_a,accYears_a,indicator_a)
                $(compoundIndicatorsExt_r(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa,accNodesModel_a,accYears_a,indicator_a)),
            compoundIndicatorsExt_r(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa,accNodesModel_a,accYears_a,indicator_a));

    option compoundIndicators_act < compoundIndicators;
    compIndicators_post = sum((accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        $compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a), 1);
);
option sparseval = 0;

* map to sub-years
compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
    $(compoundIndicators_act(accNodesModel,accYears,indicator)
        and sum((accYears_aa)$(map_accYears(accYears_a,accYears_aa)
                and compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_aa,indicator_a)
                and not accounting_indicatorBounds(accNodesModel_a,accYears_aa,indicator_a,"isVariable")), 1))
    =
sum((accYears_aa)$(map_accYears(accYears_a,accYears_aa)
                and compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_aa,indicator_a)
                and not accounting_indicatorBounds(accNodesModel_a,accYears_aa,indicator_a,"isVariable")),
        compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_aa,indicator_a)
        * yearFactor(accNodesModel,accYears,indicator,accYears_a));

* map to sub-regions
compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
    $(compoundIndicators_act(accNodesModel,accYears,indicator)
        and sum((accNodesModel_aa)$(map_accNodes(accNodesModel_a,accNodesModel_aa)
                and compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_a,indicator_a)
                and not accounting_indicatorBounds(accNodesModel_aa,accYears_a,indicator_a,"isVariable")), 1))
    =
    sum((accNodesModel_aa)$(map_accNodes(accNodesModel_a,accNodesModel_aa)
                and compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_a,indicator_a)
                and not accounting_indicatorBounds(accNodesModel_aa,accYears_a,indicator_a,"isVariable")),
        compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_a,indicator_a));

compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,"horizon",indicator_a)
    $(compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,"horizon",indicator_a)
        and not accounting_indicatorBounds(accNodesModel_a,"horizon",indicator_a,"isVariable")) = 0;
compoundIndicators(accNodesModel,accYears,indicator,"global",accYears_a,indicator_a)
    $(compoundIndicators(accNodesModel,accYears,indicator,"global",accYears_a,indicator_a)
        and not accounting_indicatorBounds("global",accYears_a,indicator_a,"isVariable")) = 0;

* ==== compound indicators for the post calculation ==== 
parameter compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a);
compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel,accYears,indicator) = 1;

set compoundIndicatorsFull_act(accNodesModel,accYears,indicator);
option compoundIndicatorsFull_act < compoundIndicatorsFull;

parameter compoundIndicatorsFullExt(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a,accNodesModel_aa,accYears_aa,indicator_aa);
parameter compoundIndicatorsFullExt_r(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa,accNodesModel_a,accYears_a,indicator_a);
compoundIndicatorsFullExt(accNodesModel,accYears,indicator,accNodesModel,accYears,indicator,accNodesModel,accYears,indicator) = 1;

compIndicators_pre = 0;
compIndicators_post = 1;

option sparseval = 1;
while(compIndicators_pre < compIndicators_post,
    compIndicators_pre = sum((accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        $compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a), 1);

    compoundIndicatorsFullExt(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a,accNodesModel_aa,accYears_aa,indicator_aa)
        $(compoundIndicatorsFull_act(accNodesModel,accYears,indicator)
            and compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
            and not accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator_a,"isVariable")
            and map_accNodes(accNodesModel_aa,accNodesModel_a)
            and map_accYears(accYears_aa,accYears_a))
        = compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
            * accounting_perIndicator(indicator_a,indicator_aa,accNodesModel_aa,accYears_aa,"perIndicator");

    option compoundIndicatorsFullExt_r < compoundIndicatorsFullExt;

    compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa)
        $(compoundIndicatorsFull_act(accNodesModel,accYears,indicator)
            and sum((accNodesModel_a,accYears_a,indicator_a)
                    $compoundIndicatorsFullExt_r(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa,accNodesModel_a,accYears_a,indicator_a), 1))
        = sum((accNodesModel_a,accYears_a,indicator_a)
                $(compoundIndicatorsFullExt_r(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa,accNodesModel_a,accYears_a,indicator_a)),
            compoundIndicatorsFullExt_r(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa,accNodesModel_a,accYears_a,indicator_a));

    option compoundIndicatorsFull_act < compoundIndicatorsFull;
    compIndicators_post = sum((accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        $compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a), 1);
);
option sparseval = 0;

* map to sub-years
compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
    $(compoundIndicatorsFull_act(accNodesModel,accYears,indicator)
        and sum((accYears_aa)$(map_accYears(accYears_a,accYears_aa)
                and compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_aa,indicator_a)
                and not accounting_indicatorBounds(accNodesModel_a,accYears_aa,indicator_a,"isVariable")), 1))
    =
    sum((accYears_aa)$(map_accYears(accYears_a,accYears_aa)
                and compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_aa,indicator_a)
                and not accounting_indicatorBounds(accNodesModel_a,accYears_aa,indicator_a,"isVariable")),
        compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_aa,indicator_a)
        * yearFactor(accNodesModel,accYears,indicator,accYears_a));

* map to sub-regions
compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
    $(compoundIndicatorsFull_act(accNodesModel,accYears,indicator)
        and sum((accNodesModel_aa)$(map_accNodes(accNodesModel_a,accNodesModel_aa)
                and compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_a,indicator_a)
                and not accounting_indicatorBounds(accNodesModel_aa,accYears_a,indicator_a,"isVariable")), 1))
    =
    sum((accNodesModel_aa)$(map_accNodes(accNodesModel_a,accNodesModel_aa)
                and compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_a,indicator_a)
                and not accounting_indicatorBounds(accNodesModel_aa,accYears_a,indicator_a,"isVariable")),
        compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_a,indicator_a));

compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,"horizon",indicator_a)
    $(compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,"horizon",indicator_a)
        and not accounting_indicatorBounds(accNodesModel_a,"horizon",indicator_a,"isVariable")) = 0;
compoundIndicatorsFull(accNodesModel,accYears,indicator,"global",accYears_a,indicator_a)
    $(compoundIndicatorsFull(accNodesModel,accYears,indicator,"global",accYears_a,indicator_a)
        and not accounting_indicatorBounds("global",accYears_a,indicator_a,"isVariable")) = 0;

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
