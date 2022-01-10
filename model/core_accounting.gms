
* ==== declaration of variables ====

variables
accounting_indicator(accNodesModel,accYears,indicator)
accounting_indicator_links(linksModel,years,indicator)
accounting_objective
  ;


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
$if exist %gams.scrDir%/accounting_converterUnits.csv $include %gams.scrDir%/accounting_converterUnits.csv
$offDelim
$if not exist %gams.scrDir%/accounting_converterUnits.csv $log "No accounting for converter units included"
;

set pc_accounting_converterActivity
    /
    perActivity         "Indicator coefficient per unit activity"
    /;
table accounting_converterActivityIn(indicator,accNodesData,converter_techs,vintage,activity,pc_accounting_converterActivity)
$onDelim
$if exist %gams.scrDir%/accounting_converterActivity.csv $include %gams.scrDir%/accounting_converterActivity.csv
$offDelim
$if not exist %gams.scrDir%/accounting_converterActivity.csv $log "No accounting for converter activities included"
;

set pc_accounting_converterStartup 
    /
    perStartup         "Indicator coefficient per unit startup"
    /;
table accounting_converterStartupIn(indicator,accNodesData,converter_techs,vintage,pc_accounting_converterStartup)
$onDelim
$if exist %gams.scrDir%/accounting_converterStartup.csv $include %gams.scrDir%/accounting_converterStartup.csv
$offDelim
$if not exist %gams.scrDir%/accounting_converterStartup.csv $log "No accounting for converter startups included"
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
$if exist %gams.scrDir%/accounting_storageUnits.csv $include %gams.scrDir%/accounting_storageUnits.csv
$offDelim
$if not exist %gams.scrDir%/accounting_storageUnits.csv $log "No accounting for storage units included"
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
$if exist %gams.scrDir%/accounting_transportLines.csv $include %gams.scrDir%/accounting_transportLines.csv
$offDelim
$if not exist %gams.scrDir%/accounting_transportLines.csv $log "No accounting for transport lines included"
;

set pc_accounting_transportDistance 
    /
    perDistanceBuild    "Indicator coefficient per new line"
    perDistanceDecom    "Indicator coefficient per decommissioned line"
    perDistanceTotal    "Indicator coefficient per existing line"
    useAnnuity          "Specify if the cost should be calculated as annuities instead of absolute cost"
    amorTime            "(Only required for annuity) The time used for the calculation of the annuity factors"
    interest            "(Only required for annuity) The interest rate used for the calculation of the annuity factors"
    /;
table accounting_transportDistanceIn(indicator,accLinksData,transport_techs,vintage,distanceType,pc_accounting_transportDistance)
$onDelim
$if exist %gams.scrDir%/accounting_transportDistance.csv $include %gams.scrDir%/accounting_transportDistance.csv
$offDelim
$if not exist %gams.scrDir%/accounting_transportDistance.csv $log "No accounting for transport distances included"
;

set pc_accounting_sourcesinkFlow 
    /
    perFlow             "Indicator coefficient per commodity flow across system borders"
    perPeak             "Indicator coefficient per peak (only applied to rescalable profiles)"
    /;
table accounting_sourcesinkFlowIn(indicator,accNodesData,years,sourcesink_techs,commodity,pc_accounting_sourcesinkFlow)
$onDelim
$if exist %gams.scrDir%/accounting_sourcesinkFlow.csv $include %gams.scrDir%/accounting_sourcesinkFlow.csv
$offDelim
$if not exist %gams.scrDir%/accounting_sourcesinkFlow.csv $log "No accounting for sourcesink flows included"
;

set pc_accounting_perIndicator
    /
    perIndicator        "Indicator coefficient per indicator used for endpoint indicators"
    /;
table accounting_perIndicatorIn(indicator,indicator,accNodesData,accYears,pc_accounting_perIndicator)
$onDelim
$if exist %gams.scrDir%/accounting_perIndicator.csv $include %gams.scrDir%/accounting_perIndicator.csv
$offDelim
$if not exist %gams.scrDir%/accounting_perIndicator.csv $log "No accounting for indicator based indicators included"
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
    mga                 "Set the indicator to a MGA distance to be maximized"
    /;
table accounting_indicatorBoundsIn(accNodesData,accYears,indicator,pc_accounting_indicatorBounds)
$onDelim
$if exist %gams.scrDir%/accounting_indicatorBounds.csv $include %gams.scrDir%/accounting_indicatorBounds.csv
$offDelim
$if not exist %gams.scrDir%/accounting_indicatorBounds.csv $log "No bounds for indicator included - no objective function set!"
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
$if exist %gams.scrDir%/accounting_indicatorBounds_links.csv $include %gams.scrDir%/accounting_indicatorBounds_links.csv
$offDelim
$if not exist %gams.scrDir%/accounting_indicatorBounds_links.csv $log "No bounds for indicator per links included"
;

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

parameter accounting_perIndicator(indicator,indicator,accNodesModel,accYears,pc_accounting_perIndicator);
accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,pc_accounting_perIndicator)
    = sum (accNodesData$sameas(accNodesModel,accNodesData), 
        accounting_perIndicatorIn(indicator,indicator_a,accNodesData,accYears,pc_accounting_perIndicator));

accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,pc_accounting_perIndicator)
    $(sum (nodesModel$sameas(accNodesModel,nodesModel), 1) > 0)
    = sum ((accNodesData,nodesData,nodesModel)
            $(aggregateNodesModel(nodesData,nodesModel) and sameas(accNodesModel,nodesModel) and sameas(accNodesData,nodesData)), 
        accounting_perIndicatorIn(indicator,indicator_a,accNodesData,accYears,pc_accounting_perIndicator));

$offEmpty
$onListing


* Make sure all required indicators end up in the model
set activeIndicators(accNodesModel,accYears,indicator);
activeIndicators(accNodesModel,accYears,indicator)
   $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj") <> 0 
$iftheni.mga %method%==mga
      or accounting_indicatorBounds(accNodesModel,accYears,indicator,"mga") <> 0
$endif.mga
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


scalar compIndicators_pre / 0 /;
scalar compIndicators_post / 1 /;

parameter compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a);
compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
    $(activeIndicators(accNodesModel,accYears,indicator)
        and sameas(accNodesModel,accNodesModel_a)
        and sameas(accYears,accYears_a)
        and sameas(indicator,indicator_a))
    = 1;

while ( compIndicators_pre < compIndicators_post,
    compIndicators_pre = sum((accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        $compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a), 1);

    compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        $(activeIndicators(accNodesModel,accYears,indicator)
            and sum((accNodesModel_aa,accYears_aa,indicator_aa)$(accounting_perIndicator(indicator_aa,indicator_a,accNodesModel_a,accYears_a,"perIndicator")
                and compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa)), 1))
    =
* map to sub-indicators
    sum((accNodesModel_aa,accYears_aa,indicator_aa)$(accounting_perIndicator(indicator_aa,indicator_a,accNodesModel_a,accYears_a,"perIndicator")
            and compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa)
            and sameas(accNodesModel_a,accNodesModel_aa)),
        accounting_perIndicator(indicator_aa,indicator_a,accNodesModel_a,accYears_a,"perIndicator"));

    compIndicators_post = sum((accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        $compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a), 1);
);

* Calculate length of years and discount rates per indicator
parameter yearFactor(accNodesModel,accYears,indicator);
yearFactor(accNodesModel,accYears,indicator)
    = 1;

yearFactor(accNodesModel,accYears,indicator)
    $(sum((accNodesModel_a,accYears_a)$(accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator,"integral")
                        and map_accYears(accYears,accYears_a)
                        and map_accRegions(accNodesModel,accNodesModel_a)), 1)
        and sum(nodesModelToCalc$sameas(nodesModelToCalc, accNodesModel), 1)
        and sum(yearsToCalc$sameas(yearsToCalc, accYears), 1))
    = sum(yearsToCalc$sameas(accYears,yearsToCalc), yearsLen(yearsToCalc));

yearFactor(accNodesModel,accYears,indicator)
    $(sum((accNodesModel_a,accYears_a)$(accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator,"endyear")
                        and map_accYears(accYears,accYears_a)
                        and map_accRegions(accNodesModel,accNodesModel_a)), 1)
        and sum(nodesModelToCalc$sameas(nodesModelToCalc, accNodesModel), 1)
        and sum(yearsToCalc$sameas(yearsToCalc, accYears), 1)
        and yearFactor(accNodesModel,accYears,indicator) = INF)
    = sum((accNodesModel_a,accYears_a)$(accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator,"endyear")
                        and map_accYears(accYears,accYears_a)
                        and map_accRegions(accNodesModel,accNodesModel_a)),
                        accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator,"endyear"));

yearFactor(accNodesModel,accYears,indicator)
    $(sum((accNodesModel_a,accYears_a)$(accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator,"discount")
                        and map_accYears(accYears,accYears_a)
                        and map_accRegions(accNodesModel,accNodesModel_a)), 1)
        and sum(nodesModelToCalc$sameas(nodesModelToCalc, accNodesModel), 1)
        and sum(yearsToCalc$sameas(yearsToCalc, accYears), 1))
    = sum((accNodesModel_a,accYears_a)$(accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator,"discount")
                        and map_accYears(accYears,accYears_a)
                        and map_accRegions(accNodesModel,accNodesModel_a)),
        yearFactor(accNodesModel,accYears,indicator)
            * (1 / (1 + accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator,"discount")))
                ** (accYears.val - smin(yearsToCalc, yearsToCalc.val)));

* map to sub-years
compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
    $(activeIndicators(accNodesModel,accYears,indicator)
        and sum((accYears_aa)$(map_accYears(accYears_a,accYears_aa)
            and compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_aa,indicator_a)), 1))
    =
    sum((accYears_aa)$(map_accYears(accYears_a,accYears_aa)
            and compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_aa,indicator_a)), 
        compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_aa,indicator_a));

* map to sub-regions
compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
    $(activeIndicators(accNodesModel,accYears,indicator)
        and sum((accNodesModel_aa)$(map_accRegions(accNodesModel_a,accNodesModel_aa)
            and compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_a,indicator_a)), 1))
    =
    sum((accNodesModel_aa)$(map_accRegions(accNodesModel_a,accNodesModel_aa)
            and compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_a,indicator_a)), 
        compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_a,indicator_a));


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

$include %modeldir%/core_accounting_annuities.gms


* ==== definition of variables ====

* set the variable levels to be fixed for years before the optimization years
accounting_indicator.l(accNodesModel,accYears,indicator)
    $activeIndicators(accNodesModel,accYears,indicator)
    = 0;

accounting_indicator.lo(accNodesModel,accYears,indicator)
    $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"useLower") <> 0 )
    = accounting_indicatorBounds(accNodesModel,accYears,indicator,"lowerValue");

accounting_indicator.up(accNodesModel,accYears,indicator)
    $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"useUpper") <> 0 )
    = accounting_indicatorBounds(accNodesModel,accYears,indicator,"upperValue");

accounting_indicator.fx(accNodesModel,accYears,indicator)
    $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"useFixed") <> 0 )
    = accounting_indicatorBounds(accNodesModel,accYears,indicator,"fixedValue");


accounting_indicator_links.lo(linksModelToCalc,yearsToCalc,indicator)
    $(accounting_indicatorBounds_links(linksModelToCalc,yearsToCalc,indicator,"useLower") <> 0 )
    = accounting_indicatorBounds_links(linksModelToCalc,yearsToCalc,indicator,"lowerValue");

accounting_indicator_links.up(linksModelToCalc,yearsToCalc,indicator)
    $(accounting_indicatorBounds_links(linksModelToCalc,yearsToCalc,indicator,"useUpper") <> 0 )
    = accounting_indicatorBounds_links(linksModelToCalc,yearsToCalc,indicator,"upperValue");

accounting_indicator_links.fx(linksModelToCalc,yearsToCalc,indicator)
    $(accounting_indicatorBounds_links(linksModelToCalc,yearsToCalc,indicator,"useFixed") <> 0 )
    = accounting_indicatorBounds_links(linksModelToCalc,yearsToCalc,indicator,"fixedValue");


* ==== declaration of equations ====

equations
Eq_accounting_indicatorCalc(accNodesModel,accYears,indicator
    ) "Calculates the level of an indicator per accounting region"
Eq_accounting_indicatorCalc_links(linksModel,years,indicator
    ) "Calculates the level of an indicator per model link"
Eq_accounting_objective "Calculates the objective value based on the specified indicator"
  ;


* ==== definition of equations ====
Eq_accounting_indicatorCalc(accNodesModel,accYearsSel(accYears),indicator)
    $activeIndicators(accNodesModel,accYears,indicator)
    ..
    accounting_indicator(accNodesModel,accYears,indicator)
    =e=

* == variable indicators ==
    sum((accNodesModel_a,accYears_a,indicator_a)
        $(compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
            and variableIndicators(accNodesModel_a,accYears_a,indicator_a)),
        accounting_indicator(accNodesModel_a,accYears_a,indicator_a))

* == converters ==
    + sum ((accNodesModel_a,nodesModelSel,accYears_a,yearsSel,indicator_a)
            $( compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
                and sameas(nodesModelSel,accNodesModel_a) and sameas(yearsSel,accYears_a)),
        compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        * yearFactor(accNodesModel_a,accYears_a,indicator_a)
        *
        ( sum ((converter_techs,vintage)
                    $(converter_availTech(nodesModelSel,yearsSel,converter_techs,vintage)
                        and accounting_converterUnits(indicator_a,nodesModelSel,converter_techs,vintage,"useAnnuity") = 0),
            converter_unitsBuild(nodesModelSel,yearsSel,converter_techs,vintage)
            * accounting_converterUnits(indicator_a,nodesModelSel,converter_techs,vintage,"perUnitBuild"))
            
        + sum ((years_a,converter_techs,vintage)
                    $(converter_availTech(nodesModelSel,years_a,converter_techs,vintage)
                        and accounting_converterUnits(indicator_a,nodesModelSel,converter_techs,vintage,"useAnnuity") = 1
                        and years_a.val + accounting_converterUnits(indicator_a,nodesModelSel,converter_techs,vintage,"amorTime") > yearsSel.val 
                        and years_a.val <= yearsSel.val ),
            converter_unitsBuild(nodesModelSel,years_a,converter_techs,vintage)
            * accounting_converterUnits(indicator_a,nodesModelSel,converter_techs,vintage,"perUnitBuild") 
            * accounting_annuityFactor_converter(indicator_a,nodesModelSel,converter_techs,vintage) )

        + sum ((converter_techs,vintage)
                    $converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage),
            converter_unitsDecom(nodesModelSel,yearsSel,converter_techs,vintage)
            * accounting_converterUnits(indicator_a,nodesModelSel,converter_techs,vintage,"perUnitDecom")

            + converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage)
            * accounting_converterUnits(indicator_a,nodesModelSel,converter_techs,vintage,"perUnitTotal") )
            
        + sum ((timeModelSel,converter_techs,vintage,activity)
                    $converter_usedTechAct(nodesModelSel,yearsSel,converter_techs,vintage,activity),
            converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
            * accounting_converterActivity(indicator_a,nodesModelSel,converter_techs,vintage,activity,"perActivity") )
        
        + sum ((timeModelSel,converter_techs,vintage)
                    $converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage),
            converter_unitStartups(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
            * accounting_converterStartup(indicator_a,nodesModelSel,converter_techs,vintage,"perStartup") )
        ) 
    )

* == storage ==
    + sum ((accNodesModel_a,nodesModelSel,accYears_a,yearsSel,indicator_a)
            $( compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
                and sameas(nodesModelSel,accNodesModel_a) and sameas(yearsSel,accYears_a)),
        compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        * yearFactor(accNodesModel_a,accYears_a,indicator_a)
        *
        ( sum ((storage_techs,vintage)
                    $(storage_availTech(nodesModelSel,yearsSel,storage_techs,vintage)
                        and accounting_storageUnits(indicator_a,nodesModelSel,storage_techs,vintage,"useAnnuity") = 0),
            storage_unitsBuild(nodesModelSel,yearsSel,storage_techs,vintage)
            * accounting_storageUnits(indicator_a,nodesModelSel,storage_techs,vintage,"perUnitBuild") )
            
        + sum ((years_a,storage_techs,vintage)
                    $(storage_availTech(nodesModelSel,yearsSel,storage_techs,vintage)
                        and accounting_storageUnits(indicator_a,nodesModelSel,storage_techs,vintage,"useAnnuity") = 1
                        and years_a.val + accounting_storageUnits(indicator_a,nodesModelSel,storage_techs,vintage,"amorTime") > yearsSel.val 
                        and years_a.val <= yearsSel.val ),
            storage_unitsBuild(nodesModelSel,years_a,storage_techs,vintage)
            * accounting_storageUnits(indicator_a,nodesModelSel,storage_techs,vintage,"perUnitBuild") 
            * accounting_annuityFactor_storage(indicator_a,nodesModelSel,storage_techs,vintage) )
            
        + sum ((storage_techs,vintage)
                    $storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage),
            storage_unitsDecom(nodesModelSel,yearsSel,storage_techs,vintage)
            * accounting_storageUnits(indicator_a,nodesModelSel,storage_techs,vintage,"perUnitDecom")

            + storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
            * accounting_storageUnits(indicator_a,nodesModelSel,storage_techs,vintage,"perUnitTotal") )
        )
    )


* == transport ==
    + sum ((accNodesModel_a,nodesModelSel,accYears_a,yearsSel,indicator_a)
            $( compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
                and sameas(nodesModelSel,accNodesModel_a) and sameas(yearsSel,accYears_a)),
        compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        * yearFactor(accNodesModel_a,accYears_a,indicator_a)
        *
        ( sum ((linksModelToCalc,transport_techs,vintage)
                    $(transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                        and transport_incidenceModel(nodesModelSel,linksModelToCalc) <> 0 
                        and accounting_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage,"useAnnuity") = 0),
            0.5
            * transport_linesBuild(linksModelToCalc,yearsSel,transport_techs,vintage)
            * accounting_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage,"perLineBuild") )

        + sum ((linksModelToCalc,years_a,transport_techs,vintage)
                    $(transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                        and transport_incidenceModel(nodesModelSel,linksModelToCalc) <> 0 
                        and accounting_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage,"useAnnuity") = 1
                        and years_a.val + accounting_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage,"amorTime") > yearsSel.val 
                        and years_a.val <= yearsSel.val ),
            0.5
            * transport_linesBuild(linksModelToCalc,years_a,transport_techs,vintage)
            * accounting_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage,"perLineBuild") 
            * accounting_annuityFactor_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage) )

        + sum ((linksModelToCalc,transport_techs,vintage,distanceType)
                    $(transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                        and transport_incidenceModel(nodesModelSel,linksModelToCalc) <> 0 
                        and accounting_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage,"useAnnuity") = 0 ),
            0.5
            * transport_linesBuild(linksModelToCalc,yearsSel,transport_techs,vintage)
            * transport_distanceParam(linksModelToCalc,distanceType,"distance")
            * accounting_transportDistance(indicator_a,linksModelToCalc,transport_techs,vintage,distanceType,"perDistanceBuild") )

        + sum ((linksModelToCalc,years_a,transport_techs,vintage,distanceType)
                    $(transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                        and transport_incidenceModel(nodesModelSel,linksModelToCalc) <> 0 
                        and accounting_transportDistance(indicator_a,linksModelToCalc,transport_techs,vintage,distanceType,"useAnnuity") = 1 
                        and years_a.val + accounting_transportDistance(indicator_a,linksModelToCalc,transport_techs,vintage,distanceType,"amorTime") > yearsSel.val 
                        and years_a.val <= yearsSel.val ),
            0.5
            * transport_linesBuild(linksModelToCalc,years_a,transport_techs,vintage)
            * transport_distanceParam(linksModelToCalc,distanceType,"distance")
            * accounting_transportDistance(indicator_a,linksModelToCalc,transport_techs,vintage,distanceType,"perDistanceBuild") 
            * accounting_annuityFactor_transportDistance(indicator_a,linksModelToCalc,transport_techs,vintage,distanceType) )

        + sum ((linksModelToCalc,transport_techs,vintage)
                    $(transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                        and transport_incidenceModel(nodesModelSel,linksModelToCalc) <> 0 ),
            0.5
            * transport_linesDecom(linksModelToCalc,yearsSel,transport_techs,vintage)
            * accounting_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage,"perLineDecom") 
            
            + 0.5
            * transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
            * accounting_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage,"perLineTotal") 
                       
            + 0.5
            * sum (distanceType,
                transport_linesDecom(linksModelToCalc,yearsSel,transport_techs,vintage)
                * transport_distanceParam(linksModelToCalc,distanceType,"distance")
                * accounting_transportDistance(indicator_a,linksModelToCalc,transport_techs,vintage,distanceType,"perDistanceDecom")
                
                + transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
                * transport_distanceParam(linksModelToCalc,distanceType,"distance")
                * accounting_transportDistance(indicator_a,linksModelToCalc,transport_techs,vintage,distanceType,"perDistanceTotal")) 
            
            + 0.5
            * sum (timeModelSel, 
                transport_flowAlong(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
                * ( accounting_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage,"perFlow")
                    + accounting_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage,"perFlowAlong"))
                
                + transport_flowAgainst(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
                * ( accounting_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage,"perFlow")
                    + accounting_transportLines(indicator_a,linksModelToCalc,transport_techs,vintage,"perFlowAgainst"))) 
            )
        )
    )


* == sources / sinks ==
    + sum ((accNodesModel_a,nodesModelSel,accYears_a,yearsSel,indicator_a)
            $( compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
                and sameas(nodesModelSel,accNodesModel_a) and sameas(yearsSel,accYears_a)),
        compoundIndicators(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        * yearFactor(accNodesModel_a,accYears_a,indicator_a)
        *
        sum ((timeModelSel,sourcesink_techs,commodity)
                $sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity),
            sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
            * accounting_sourcesinkFlow(indicator_a,nodesModelSel,yearsSel,sourcesink_techs,commodity,"perFlow") )
    );


Eq_accounting_indicatorCalc_links(linksModelToCalc,yearsSel,indicator)
    $activeIndicators_links(linksModelToCalc,yearsSel,indicator)
    ..
    accounting_indicator_links(linksModelToCalc,yearsSel,indicator)
    =e=
    sum ((transport_techs,vintage)
                $(transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                    and accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"useAnnuity") = 0),
        transport_linesBuild(linksModelToCalc,yearsSel,transport_techs,vintage)
        * accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perLineBuild") )

    + sum ((years_a,transport_techs,vintage)
                $(transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                    and accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"useAnnuity") = 1
                    and years_a.val + accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"amorTime") > yearsSel.val 
                    and years_a.val <= yearsSel.val ),
        transport_linesBuild(linksModelToCalc,years_a,transport_techs,vintage)
        * accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perLineBuild") 
        * accounting_annuityFactor_transportLines(indicator,linksModelToCalc,transport_techs,vintage) )

    + sum ((transport_techs,vintage,distanceType)
                $(transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                    and accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"useAnnuity") = 0 ),
        transport_linesBuild(linksModelToCalc,yearsSel,transport_techs,vintage)
        * transport_distanceParam(linksModelToCalc,distanceType,"distance")
        * accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"perDistanceBuild") )

    + sum ((years_a,transport_techs,vintage,distanceType)
                $(transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                    and accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"useAnnuity") = 1 
                    and years_a.val + accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"amorTime") > yearsSel.val 
                    and years_a.val <= yearsSel.val ),
        transport_linesBuild(linksModelToCalc,years_a,transport_techs,vintage)
        * transport_distanceParam(linksModelToCalc,distanceType,"distance")
        * accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"perDistanceBuild") 
        * accounting_annuityFactor_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType) )

    + sum ((transport_techs,vintage)
                $(transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)),
        transport_linesDecom(linksModelToCalc,yearsSel,transport_techs,vintage)
        * accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perLineDecom") 
        
        + transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
        * accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perLineTotal") 
        
        + sum (distanceType,
            transport_linesDecom(linksModelToCalc,yearsSel,transport_techs,vintage)
            * transport_distanceParam(linksModelToCalc,distanceType,"distance")
            * accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"perDistanceDecom")
            
            + transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
            * transport_distanceParam(linksModelToCalc,distanceType,"distance")
            * accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"perDistanceTotal")) 
        
        + sum (timeModelSel, 
            transport_flowAlong(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
            * ( accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perFlow")
                + accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perFlowAlong"))
            
            + transport_flowAgainst(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
            * ( accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perFlow")
                + accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perFlowAgainst"))) 
    );


Eq_accounting_objective
    ..
    accounting_objective
    =e=
    sum ((accNodesModel,accYears,indicator)
            $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj") <> 0 ),
        accounting_indicator(accNodesModel,accYears,indicator) )


* ==== model definition ====

Model M_core_accounting
/
Eq_accounting_indicatorCalc
Eq_accounting_indicatorCalc_links
Eq_accounting_objective
/;
