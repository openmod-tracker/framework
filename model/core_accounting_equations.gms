
* ==== declaration of variables ====

variables
accounting_indicator(accNodesModel,accYears,indicator)
accounting_indicator_links(linksModel,years,indicator)
accounting_objective
  ;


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
Eq_accounting_indicatorCalc(accNodesModel,accYears,indicator)
    $(( activeIndicators(accNodesModel,accYears,indicator)
        and not variableIndicators(accNodesModel,accYears,indicator) )
        and not accYearsToFix(accYears))
    ..
    accounting_indicator(accNodesModel,accYears,indicator)
    =e=

* map indicators based on years and nodes mappings
    sum((accNodesModel_a,accYears_a)
            $(map_accRegions(accNodesModel_a,accNodesModel)
                and map_accYears(accYears_a,accYears)
                and activeIndicators(accNodesModel_a,accYears_a,indicator)),
        accounting_indicator(accNodesModel_a,accYears_a,indicator))

    + sum((accNodesModel_a,yearsToCalc)
            $(map_accRegions(accNodesModel_a,accNodesModel)
                and sameas(accYears,yearsToCalc)
                and activeIndicators(accNodesModel_a,accYears,indicator)),
        accounting_indicator(accNodesModel_a,accYears,indicator))
        
    + sum((nodesModelToCalc,accYears_a)
            $( map_accYears(accYears_a,accYears)
                and sameas(accNodesModel,nodesModelToCalc)
                and activeIndicators(accNodesModel,accYears_a,indicator)),
        accounting_indicator(accNodesModel,accYears_a,indicator))


* map indicators to indicators if accounting nodes / years are model nodes / years
    + sum(indicator_a
            $( accounting_perIndicator(indicator,indicator_a,accYears,"perIndicator") <> 0
                and activeIndicators(accNodesModel,accYears,indicator_a)
                and sum(nodesModelToCalc$sameas(accNodesModel, nodesModelToCalc), 1)
                and sum(yearsToCalc$sameas(accYears, yearsToCalc), 1)),
        accounting_indicator(accNodesModel,accYears,indicator_a)
        * accounting_perIndicator(indicator,indicator_a,accYears,"perIndicator") )



* == converters ==
    + sum ((nodesModelSel,yearsSel)
            $( sameas(nodesModelSel,accNodesModel) 
                and sameas(yearsSel,accYears)),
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
        
        + sum ((timeModelSel,converter_techs,vintage)
                    $converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage),
            converter_unitStartups(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
            * accounting_converterStartup(indicator,converter_techs,vintage,"perStartup") )

        + sum ((timeModelSel,converter_techs,vintage)
                    $converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage),
            converter_rampPos(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
            * (accounting_converterStartup(indicator,converter_techs,vintage,"perRamp")
               + accounting_converterStartup(indicator,converter_techs,vintage,"perRampPos"))

            + converter_rampNeg(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage)
            * (accounting_converterStartup(indicator,converter_techs,vintage,"perRamp")
               + accounting_converterStartup(indicator,converter_techs,vintage,"perRampNeg")))

    )

* == storage ==
    + sum ((nodesModelSel,yearsSel)
            $(sameas(nodesModelSel,accNodesModel) 
                and sameas(yearsSel,accYears)),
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
            $(sameas(nodesModelSel,accNodesModel) 
                and sameas(yearsSel,accYears)),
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
                * accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perDistanceTotal")) 
            
            + 0.5
            * sum (timeModelSel, 
                transport_flowAlong(timeModelSel,linksModel,yearsSel,transport_techs,vintage)
                * ( accounting_transportLines(indicator,transport_techs,vintage,"perFlow")
                    + accounting_transportLines(indicator,transport_techs,vintage,"perFlowAlong"))
                
                + transport_flowAgainst(timeModelSel,linksModel,yearsSel,transport_techs,vintage)
                * ( accounting_transportLines(indicator,transport_techs,vintage,"perFlow")
                    + accounting_transportLines(indicator,transport_techs,vintage,"perFlowAgainst"))) 

            + 0.5
            * sum ((timeModelSel, distanceType), 
                transport_flowAlong(timeModelSel,linksModel,yearsSel,transport_techs,vintage)
                * transport_distanceParam(linksModel,distanceType,"distance")
                * (accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perFlow")
                    + accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perFlowAlong"))
                
                + transport_flowAgainst(timeModelSel,linksModel,yearsSel,transport_techs,vintage)
                * transport_distanceParam(linksModel,distanceType,"distance")
                * (accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perFlow")
                    + accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perFlowAgainst"))) 


        )
    )


* == sources / sinks ==
    + sum ((nodesModelSel,yearsSel)
            $(sameas(nodesModelSel,accNodesModel) 
                and sameas(yearsSel,accYears)),
        sum ((timeModelSel,sourcesink_techs,commodity)
                $sourcesink_enabled(nodesModelSel,yearsSel,sourcesink_techs,commodity),
            sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,sourcesink_techs,commodity)
            * accounting_sourcesinkFlow(indicator,yearsSel,sourcesink_techs,commodity,"perFlow") )
    );


Eq_accounting_indicatorCalc_links(linksModelToCalc,yearsSel,indicator)
    $activeIndicators_links(linksModelToCalc,yearsSel,indicator)
    ..
    accounting_indicator_links(linksModelToCalc,yearsSel,indicator)
    =e=
    sum ((transport_techs,vintage)
                $(transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                    and accounting_transportLines(indicator,transport_techs,vintage,"useAnnuity") = 0),
        transport_linesBuild(linksModelToCalc,yearsSel,transport_techs,vintage)
        * accounting_transportLines(indicator,transport_techs,vintage,"perLineBuild") )

    + sum ((years_a,transport_techs,vintage)
                $(transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                    and accounting_transportLines(indicator,transport_techs,vintage,"useAnnuity") = 1
                    and years_a.val + accounting_transportLines(indicator,transport_techs,vintage,"amorTime") > yearsSel.val 
                    and years_a.val <= yearsSel.val ),
        transport_linesBuild(linksModelToCalc,years_a,transport_techs,vintage)
        * accounting_transportLines(indicator,transport_techs,vintage,"perLineBuild") 
        * accounting_annuityFactor_transportLines(indicator,transport_techs,vintage) )

    + sum ((transport_techs,vintage,distanceType)
                $(transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                    and accounting_transportLines(indicator,transport_techs,vintage,"useAnnuity") = 0 ),
        transport_linesBuild(linksModelToCalc,yearsSel,transport_techs,vintage)
        * transport_distanceParam(linksModelToCalc,distanceType,"distance")
        * accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perDistanceBuild") )

    + sum ((years_a,transport_techs,vintage,distanceType)
                $(transport_availTech(linksModelToCalc,yearsSel,transport_techs,vintage)
                    and accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"useAnnuity") = 1 
                    and years_a.val + accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"amorTime") > yearsSel.val 
                    and years_a.val <= yearsSel.val ),
        transport_linesBuild(linksModelToCalc,years_a,transport_techs,vintage)
        * transport_distanceParam(linksModelToCalc,distanceType,"distance")
        * accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perDistanceBuild") 
        * accounting_annuityFactor_transportDistance(indicator,transport_techs,vintage,distanceType) )

    + sum ((transport_techs,vintage)
                $(transport_usedTech(linksModelToCalc,yearsSel,transport_techs,vintage)),
        transport_linesDecom(linksModelToCalc,yearsSel,transport_techs,vintage)
        * accounting_transportLines(indicator,transport_techs,vintage,"perLineDecom") 
        
        + transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
        * accounting_transportLines(indicator,transport_techs,vintage,"perLineTotal") 
        
        + sum (distanceType,
            transport_linesDecom(linksModelToCalc,yearsSel,transport_techs,vintage)
            * transport_distanceParam(linksModelToCalc,distanceType,"distance")
            * accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perDistanceDecom")
            
            + transport_linesTotal(linksModelToCalc,yearsSel,transport_techs,vintage)
            * transport_distanceParam(linksModelToCalc,distanceType,"distance")
            * accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perDistanceTotal")) 
        
        + sum (timeModelSel, 
            transport_flowAlong(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
            * ( accounting_transportLines(indicator,transport_techs,vintage,"perFlow")
                + accounting_transportLines(indicator,transport_techs,vintage,"perFlowAlong"))
            
            + transport_flowAgainst(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
            * ( accounting_transportLines(indicator,transport_techs,vintage,"perFlow")
                + accounting_transportLines(indicator,transport_techs,vintage,"perFlowAgainst")))  

        + sum ((timeModelSel, distanceType), 
            transport_flowAlong(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
            * transport_distanceParam(linksModelToCalc,distanceType,"distance")
            * (accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perFlow")
                + accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perFlowAlong"))
            
            + transport_flowAgainst(timeModelSel,linksModelToCalc,yearsSel,transport_techs,vintage)
            * transport_distanceParam(linksModelToCalc,distanceType,"distance")
            * (accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perFlow")
                + accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"perFlowAgainst"))) 
    );


Eq_accounting_objective
    ..
    accounting_objective
    =e=
    sum ((accNodesModel,accYears,indicator)
            $(accounting_indicatorBounds(accNodesModel,accYears,indicator,"obj") <> 0 ),
        accounting_indicator(accNodesModel,accYears,indicator) );


* ==== model definition ====

Model M_core_accounting
/
Eq_accounting_indicatorCalc
Eq_accounting_indicatorCalc_links
Eq_accounting_objective
/;
