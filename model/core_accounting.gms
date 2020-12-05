
* ==== sets and mappings for aggregations ====

set accounting_accNodes / global /;
set accNodesData
/
  #accounting_accNodes
  #nodesData
/;

set accNodesModel
/
  #accounting_accNodes
  #nodesModelToCalc
/;
alias(accNodesModel,accNodesModel_a);

set accounting_accYears / horizon /;
set accYears 
/
  #accounting_accYears
  #years
/;
alias(accYears,accYears_a);

set map_accModelRegions(nodesModel,accNodesModel);
set map_accAccRegions(accNodesModel,accNodesModel);
set map_accModelYears(years,accYears);
set map_accAccYears(accYears,accYears);

* TODO: load mapping from data for additional accounting regions
map_accModelRegions(nodesModelToCalc,accNodesModel)$(sameas(nodesModelToCalc,accNodesModel)) = yes;
map_accModelRegions(nodesModel,"global") = yes;
map_accAccRegions(accNodesModel,accNodesModel_a)$(sameas(accNodesModel,accNodesModel_a)) = yes;
map_accAccRegions(accNodesModel,"global") = yes;

map_accModelYears(yearsToCalc,accYears)$(sameas(yearsToCalc,accYears)) = yes;
map_accModelYears(yearsToCalc,"horizon") = yes;
map_accAccYears(accYears,accYears_a)$(sameas(accYears,accYears_a)) = yes;
map_accAccYears(accYears,"horizon") = yes;

set accNodesModelSel(accNodesModel);
set accYearsSel(accYears);
set accYearsToFix(accYears);
option accNodesModelSel < map_accModelRegions;
option accYearsSel < map_accModelYears;


* ==== declaration of variables ====

variables
accounting_indicator(accNodesModel,accYears,indicator)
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
table accounting_converterUnits(indicator,converter_techs,vintage,pc_accounting_converterUnits)
$ondelim
$if exist %gams.scrDir%/accounting_converterUnits.csv $include %gams.scrDir%/accounting_converterUnits.csv
$offdelim
$if not exist %gams.scrDir%/accounting_converterUnits.csv $log "No accounting for converter units included"
;


set pc_accounting_converterActivity 
    /
    perActivity         "Indicator coefficient per unit activity"
    /;
table accounting_converterActivity(indicator,converter_techs,vintage,activity,pc_accounting_converterActivity)
$ondelim
$if exist %gams.scrDir%/accounting_converterActivity.csv $include %gams.scrDir%/accounting_converterActivity.csv
$offdelim
$if not exist %gams.scrDir%/accounting_converterActivity.csv $log "No accounting for converter activities included"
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
table accounting_storageUnits(indicator,storage_techs,vintage,pc_accounting_storageUnits)
$ondelim
$if exist %gams.scrDir%/accounting_storageUnits.csv $include %gams.scrDir%/accounting_storageUnits.csv
$offdelim
$if not exist %gams.scrDir%/accounting_storageUnits.csv $log "No accounting for storage units included"
;


set pc_accounting_transportLines 
    /
    perLineBuild        "Indicator coefficient per new line"
    perLineDecom        "Indicator coefficient per decommissioned line"
    perLineTotal        "Indicator coefficient per existing line"
    useAnnuity          "Specify if the cost should be calculated as annuities instead of absolute cost"
    amorTime            "(Only required for annuity) The time used for the calculation of the annuity factors"
    interest            "(Only required for annuity) The interest rate used for the calculation of the annuity factors"
    /;
table accounting_transportLines(indicator,transport_techs,vintage,pc_accounting_transportLines)
$ondelim
$if exist %gams.scrDir%/accounting_transportLines.csv $include %gams.scrDir%/accounting_transportLines.csv
$offdelim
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
table accounting_transportDistance(indicator,transport_techs,vintage,distanceType,pc_accounting_transportDistance)
$ondelim
$if exist %gams.scrDir%/accounting_transportDistance.csv $include %gams.scrDir%/accounting_transportDistance.csv
$offdelim
$if not exist %gams.scrDir%/accounting_transportDistance.csv $log "No accounting for transport distances included"
;


set pc_accounting_sourcesinkFlow 
    /
    perFlow             "Indicator coefficient per commodity flow across system borders"
    perPeak             "Indicator coefficient per peak (only applied to rescalable profiles)"
    /;
table accounting_sourcesinkFlow(indicator,years,sourcesink_techs,commodity,pc_accounting_sourcesinkFlow)
$ondelim
$if exist %gams.scrDir%/accounting_sourcesinkFlow.csv $include %gams.scrDir%/accounting_sourcesinkFlow.csv
$offdelim
$if not exist %gams.scrDir%/accounting_sourcesinkFlow.csv $log "No accounting for sourcesink flows included"
;


set pc_accounting_perIndicator
    /
    perIndicator        "Indicator coefficient per indicator used for endpoint indicators"
    /;
table accounting_perIndicator(indicator,indicator,accYears,pc_accounting_perIndicator)
$ondelim
$if exist %gams.scrDir%/accounting_perIndicator.csv $include %gams.scrDir%/accounting_perIndicator.csv
$offdelim
$if not exist %gams.scrDir%/accounting_perIndicator.csv $log "No accounting for indicator based indicators included"
;


set pc_accounting_indicatorBounds
    /
    obj                 "Set the indicator to be the objective value, -1 for minimization, 1 for maximization"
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
$ondelim
$if exist %gams.scrDir%/accounting_indicatorBounds.csv $include %gams.scrDir%/accounting_indicatorBounds.csv
$offdelim
$if not exist %gams.scrDir%/accounting_indicatorBounds.csv $log "No bounds for indicator included - no objective function set!"
;

parameter accounting_indicatorBounds(accNodesModel,accYears,indicator,pc_accounting_indicatorBounds);

* TODO: separate between sums and smax for bool values

accounting_indicatorBounds(accNodesModel,accYears,indicator,pc_accounting_indicatorBounds)
    $( sum (nodesModel$sameas(accNodesModel,nodesModel), 1) > 0) 
    = sum ((accNodesData,nodesData,nodesModel)
            $(aggregateNodesModel(nodesData,nodesModel) and sameas(accNodesModel,nodesModel) and sameas(accNodesData,nodesData)), 
        accounting_indicatorBoundsIn(accNodesData,accYears,indicator,pc_accounting_indicatorBounds));

accounting_indicatorBounds(accNodesModel,accYears,indicator,pc_accounting_indicatorBounds)
    $( sum (accounting_accNodes$sameas(accNodesModel,accounting_accNodes), 1) > 0) 
    = sum (accNodesData$sameas(accNodesData,accNodesModel), 
        accounting_indicatorBoundsIn(accNodesData,accYears,indicator,pc_accounting_indicatorBounds));

$offEmpty
$onListing


* Make sure all required indicators end up in the model
set activeIndicators(accNodesModel,accYears,indicator);
activeIndicators(accNodesModel,accYears,indicator)
   $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj") <> 0 
      OR accounting_indicatorBounds(accNodesModel,accYears,indicator,"useFixed") <> 0
      OR accounting_indicatorBounds(accNodesModel,accYears,indicator,"useLower") <> 0
      OR accounting_indicatorBounds(accNodesModel,accYears,indicator,"useUpper") <> 0 )
   = yes;

* inherit indicators requirements for derived indicators
scalar numIndicators_pre / 0 /;
scalar numIndicators_post / 1 /;
set indicatorPerIndicator(indicator,indicator);
option indicatorPerIndicator < accounting_perIndicator;

while ( numIndicators_pre < numIndicators_post,
    numIndicators_pre = sum(activeIndicators(accNodesModel,accYears,indicator), 1);
    
    activeIndicators(accNodesModel,accYears,indicator)
        $(sum((accNodesModel_a,accYears_a,indicator_a)
                $( accounting_perIndicator(indicator_a,indicator,accYears_a,"perIndicator") <> 0
                    and map_accAccRegions(accNodesModel_a,accNodesModel) 
                    and map_accAccYears(accYears_a,accYears)), 1))
        = yes;
        
    numIndicators_post = sum(activeIndicators(accNodesModel,accYears,indicator), 1);
    display numIndicators_pre, numIndicators_post;
);


* Check if the objective value and optimization sense is set correctly
scalar opti_values, opti_sense;
opti_values = sum((accNodesModel,accYears,indicator)$(accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj") <> 0), 1);
opti_sense = sum((accNodesModel,accYears,indicator), accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj"));
abort$(opti_values < 1)
    "Core_Accounting: No indicator specified as objective value"
abort$(opti_values > 1)
    "Core_Accounting: Too many indicators specified as objective value"
abort$(opti_sense <> -1 AND opti_sense <> 1)
    "Core_Accounting: Optimization sense has to be either -1 or 1"

$include %modeldir%/core_accounting_annuities.gms


* ==== definition of variables ====

accounting_indicator.l(accNodesModel,accYears,indicator)
    $activeIndicators(accNodesModel,accYears,indicator)
    = 0;
    
* Execute_unload "debug_indicators.gdx" map_accAccRegions, map_accAccYears, accounting_indicator, accounting_perIndicator, activeIndicators;


* ==== declaration of equations ====

equations
Eq_accounting_indicatorCalc(accNodesModel,accYears,indicator
    ) "Calculates the level of an indicator "
Eq_accounting_useFixedBound(accNodesModel,accYears,indicator
    ) "Fixes the level of an indicator "
Eq_accounting_useLowerBound(accNodesModel,accYears,indicator
    ) "Limits the lower bound for an indicator"
Eq_accounting_useUpperBound(accNodesModel,accYears,indicator
    ) "Limits the upper bound for an indicator"
Eq_accounting_objective "Calculates the objective value based on the specified indicator"
  ;


* ==== definition of equations ====

Eq_accounting_indicatorCalc(accNodesModelSel,accYearsSel,indicator)
    $(activeIndicators(accNodesModelSel,accYearsSel,indicator)
        and not accYearsToFix(accYearsSel))
    ..
    accounting_indicator(accNodesModelSel,accYearsSel,indicator)
    =e=

* == indicators ==
    sum ((accYears_a,indicator_a)
            $map_accAccYears(accYears_a,accYearsSel),
        accounting_indicator(accNodesModelSel,accYears_a,indicator_a)
        * accounting_perIndicator(indicator,indicator_a,accYears_a,"perIndicator"))

* == converters ==
    + sum ((nodesModelSel,yearsSel)
            $( map_accModelRegions(nodesModelSel,accNodesModelSel) 
                AND map_accModelYears(yearsSel,accYearsSel)),
        sum ((converter_techs,vintage)
                    $(converter_availTech(nodesModelSel,yearsSel,converter_techs,vintage)
                        and accounting_converterUnits(indicator,converter_techs,vintage,"useAnnuity") = 0),
            converter_unitsBuild(nodesModelSel,yearsSel,converter_techs,vintage)
            * accounting_converterUnits(indicator,converter_techs,vintage,"perUnitBuild"))
            
        + sum ((years_a,converter_techs,vintage)
                    $(converter_availTech(nodesModelSel,years_a,converter_techs,vintage)
                        and accounting_converterUnits(indicator,converter_techs,vintage,"useAnnuity") = 1
                        and years_a.val + accounting_converterUnits(indicator,converter_techs,vintage,"amorTime") > yearsSel.val 
                        and years_a.val <= yearsSel.val ),
            converter_unitsBuild(nodesModelSel,years_a,converter_techs,vintage)
            * accounting_converterUnits(indicator,converter_techs,vintage,"perUnitBuild") 
            * accounting_annuityFactor_converter(indicator,converter_techs,vintage) )

        + sum ((converter_techs,vintage)
                    $converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage),
            converter_unitsDecom(nodesModelSel,yearsSel,converter_techs,vintage)
            * accounting_converterUnits(indicator,converter_techs,vintage,"perUnitDecom")

            + converter_unitsTotal(nodesModelSel,yearsSel,converter_techs,vintage)
            * accounting_converterUnits(indicator,converter_techs,vintage,"perUnitTotal") )
            
        + sum ((timeModelSel,converter_techs,vintage,activity)
                    $converter_usedTechAct(nodesModelSel,yearsSel,converter_techs,vintage,activity),
            converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
            * accounting_converterActivity(indicator,converter_techs,vintage,activity,"perActivity") )
    )

* == storage ==
    + sum ((nodesModelSel,yearsSel)
            $(map_accModelRegions(nodesModelSel,accNodesModelSel) 
                AND map_accModelYears(yearsSel,accYearsSel)),
                
        sum ((storage_techs,vintage)
                    $(storage_availTech(nodesModelSel,yearsSel,storage_techs,vintage)
                        and accounting_storageUnits(indicator,storage_techs,vintage,"useAnnuity") = 0),
            storage_unitsBuild(nodesModelSel,yearsSel,storage_techs,vintage)
            * accounting_storageUnits(indicator,storage_techs,vintage,"perUnitBuild") )
            
        + sum ((years_a,storage_techs,vintage)
                    $(storage_availTech(nodesModelSel,yearsSel,storage_techs,vintage)
                        and accounting_storageUnits(indicator,storage_techs,vintage,"useAnnuity") = 1
                        and years_a.val + accounting_storageUnits(indicator,storage_techs,vintage,"amorTime") > yearsSel.val 
                        and years_a.val <= yearsSel.val ),
            storage_unitsBuild(nodesModelSel,years_a,storage_techs,vintage)
            * accounting_storageUnits(indicator,storage_techs,vintage,"perUnitBuild") 
            * accounting_annuityFactor_storage(indicator,storage_techs,vintage) )
            
        + sum ((storage_techs,vintage)
                    $storage_usedTech(nodesModelSel,yearsSel,storage_techs,vintage),
            storage_unitsDecom(nodesModelSel,yearsSel,storage_techs,vintage)
            * accounting_storageUnits(indicator,storage_techs,vintage,"perUnitDecom")

            + storage_unitsTotal(nodesModelSel,yearsSel,storage_techs,vintage)
            * accounting_storageUnits(indicator,storage_techs,vintage,"perUnitTotal") )
    )


* == transport ==
    + sum ((nodesModelSel,yearsSel)
            $(map_accModelRegions(nodesModelSel,accNodesModelSel) 
                and map_accModelYears(yearsSel,accYearsSel)),

        sum ((linksModel,transport_techs,vintage)
                    $(transport_availTech(linksModel,yearsSel,transport_techs,vintage)
                        and linksModelToCalc(linksModel)
                        and transport_incidenceModel(nodesModelSel,linksModel) <> 0 
                        and accounting_transportLines(indicator,transport_techs,vintage,"useAnnuity") = 0),
            0.5
            * transport_linesBuild(linksModel,yearsSel,transport_techs,vintage)
            * accounting_transportLines(indicator,transport_techs,vintage,"perLineBuild") )

        + sum ((linksModel,years_a,transport_techs,vintage)
                    $(transport_availTech(linksModel,yearsSel,transport_techs,vintage)
                        and linksModelToCalc(linksModel)
                        and transport_incidenceModel(nodesModelSel,linksModel) <> 0 
                        and accounting_transportLines(indicator,transport_techs,vintage,"useAnnuity") = 1
                        and years_a.val + accounting_transportLines(indicator,transport_techs,vintage,"amorTime") > yearsSel.val 
                        and years_a.val <= yearsSel.val ),
            0.5
            * transport_linesBuild(linksModel,years_a,transport_techs,vintage)
            * accounting_transportLines(indicator,transport_techs,vintage,"perLineBuild") 
            * accounting_annuityFactor_transportLines(indicator,transport_techs,vintage) )

        + sum ((linksModel,transport_techs,vintage,distanceType)
                    $(transport_availTech(linksModel,yearsSel,transport_techs,vintage)
                        and linksModelToCalc(linksModel)
                        and transport_incidenceModel(nodesModelSel,linksModel) <> 0 
                        and accounting_transportLines(indicator,transport_techs,vintage,"useAnnuity") = 0 ),
            0.5
            * transport_linesBuild(linksModel,yearsSel,transport_techs,vintage)
            * transport_distanceParam(linksModel,distanceType,"distance")
            * accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perDistanceBuild") )

        + sum ((linksModel,years_a,transport_techs,vintage,distanceType)
                    $(transport_availTech(linksModel,yearsSel,transport_techs,vintage)
                        and linksModelToCalc(linksModel)
                        and transport_incidenceModel(nodesModelSel,linksModel) <> 0 
                        and accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"useAnnuity") = 1 
                        and years_a.val + accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"amorTime") > yearsSel.val 
                        and years_a.val <= yearsSel.val ),
            0.5
            * transport_linesBuild(linksModel,years_a,transport_techs,vintage)
            * transport_distanceParam(linksModel,distanceType,"distance")
            * accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perDistanceBuild") 
            * accounting_annuityFactor_transportDistance(indicator,transport_techs,vintage,distanceType) )

        + sum ((linksModel,transport_techs,vintage)
                    $(transport_usedTech(linksModel,yearsSel,transport_techs,vintage)
                        and linksModelToCalc(linksModel)
                        and transport_incidenceModel(nodesModelSel,linksModel) <> 0 ),
            0.5
            * transport_linesDecom(linksModel,yearsSel,transport_techs,vintage)
            * accounting_transportLines(indicator,transport_techs,vintage,"perLineDecom") 
            
            + 0.5
            * transport_linesTotal(linksModel,yearsSel,transport_techs,vintage)
            * accounting_transportLines(indicator,transport_techs,vintage,"perLineTotal") 
                       
            + 0.5
            * sum (distanceType,
                transport_linesDecom(linksModel,yearsSel,transport_techs,vintage)
                * transport_distanceParam(linksModel,distanceType,"distance")
                * accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perDistanceDecom")
                
                + transport_linesTotal(linksModel,yearsSel,transport_techs,vintage)
                * transport_distanceParam(linksModel,distanceType,"distance")
                * accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perDistanceTotal")) )
    )


* == sources / sinks ==
    + sum ((nodesModelSel,yearsSel)
            $(map_accModelRegions(nodesModelSel,accNodesModelSel) 
                AND map_accModelYears(yearsSel,accYearsSel)),
        sum ((timeModelSel,sourcesink_techs,commodity)
                $sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity),
            sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
            * accounting_sourcesinkFlow(indicator,yearsSel,sourcesink_techs,commodity,"perFlow") )

        + sum ((sourcesink_techs,commodity)
                $sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity),
            sourcesink_rescaleFactor(nodesModelSel,yearsSel,sourcesink_techs,commodity)
            * accounting_sourcesinkFlow(indicator,yearsSel,sourcesink_techs,commodity,"perPeak") )
    );


Eq_accounting_useFixedBound(accNodesModelSel,accYearsSel,indicator)
    $(accounting_indicatorBounds(accNodesModelSel,accYearsSel,indicator,"useFixed") <> 0 )
    ..
    accounting_indicator(accNodesModelSel,accYearsSel,indicator)
    =e=
    accounting_indicatorBounds(accNodesModelSel,accYearsSel,indicator,"fixedValue");

Eq_accounting_useLowerBound(accNodesModelSel,accYearsSel,indicator)
    $(accounting_indicatorBounds(accNodesModelSel,accYearsSel,indicator,"useLower") <> 0 )
    ..
    accounting_indicator(accNodesModelSel,accYearsSel,indicator)
    =g=
    accounting_indicatorBounds(accNodesModelSel,accYearsSel,indicator,"lowerValue");

Eq_accounting_useUpperBound(accNodesModelSel,accYearsSel,indicator)
    $(accounting_indicatorBounds(accNodesModelSel,accYearsSel,indicator,"useUpper") <> 0 )
    ..
    accounting_indicator(accNodesModelSel,accYearsSel,indicator)
    =l=
    accounting_indicatorBounds(accNodesModelSel,accYearsSel,indicator,"upperValue");

Eq_accounting_objective
    ..
    accounting_objective
    =e=
    sum ((accNodesModelSel,accYearsSel,indicator)
            $(accounting_indicatorBounds(accNodesModelSel,accYearsSel,indicator,"obj") <> 0 ),
        accounting_indicator(accNodesModelSel,accYearsSel,indicator) );


* ==== model definition ====

Model M_core_accounting
/
Eq_accounting_indicatorCalc
Eq_accounting_useFixedBound
Eq_accounting_useLowerBound
Eq_accounting_useUpperBound
Eq_accounting_objective
/;
