$ifthene.postcalc %postcalc%

* ==== results postcalc ====

* converter capacity information

converter_ratedInput(converter_techs,vintage,commodity)
    $(converter_techParam(converter_techs,vintage,"lifeTime") > 0)
    = smin(activity$converter_usedAct(converter_techs,vintage,activity), 
            converter_coefficient(converter_techs,vintage,activity,commodity,"coefficient"));
converter_ratedInput(converter_techs,vintage,commodity)
    $(converter_ratedInput(converter_techs,vintage,commodity) > 0)
    = 0;

converter_ratedOutput(converter_techs,vintage,commodity)
    $(converter_techParam(converter_techs,vintage,"lifeTime") > 0)
    = smax(activity$converter_usedAct(converter_techs,vintage,activity), 
            converter_coefficient(converter_techs,vintage,activity,commodity,"coefficient"));
converter_ratedOutput(converter_techs,vintage,commodity)
    $(converter_ratedOutput(converter_techs,vintage,commodity) < 0)
    = 0;

converter_caps(%selscen%nodesModelToCalc,years,converter_techs,commodity,"build")
    $sum(vintage$converter_unitsBuild.l(nodesModelToCalc,years,converter_techs,vintage), 1)
    = sum(vintage
            $(converter_ratedOutput(converter_techs,vintage,commodity) > 0),
        converter_unitsBuild.l(nodesModelToCalc,years,converter_techs,vintage)
        * converter_ratedOutput(converter_techs,vintage,commodity));

converter_caps(%selscen%nodesModelToCalc,years,converter_techs,commodity,"decom")
    $sum(vintage$converter_unitsDecom.l(nodesModelToCalc,years,converter_techs,vintage), 1)
    = sum(vintage
            $(converter_ratedOutput(converter_techs,vintage,commodity) > 0),
        converter_unitsDecom.l(nodesModelToCalc,years,converter_techs,vintage)
        * converter_ratedOutput(converter_techs,vintage,commodity));

converter_caps(%selscen%nodesModelToCalc,years,converter_techs,commodity,"total")
    $sum(vintage$(converter_unitsTotal.l(nodesModelToCalc,years,converter_techs,vintage)
            and converter_ratedOutput(converter_techs,vintage,commodity) > 0), 1)
    = sum(vintage
            $(converter_ratedOutput(converter_techs,vintage,commodity) > 0),
        converter_unitsTotal.l(nodesModelToCalc,years,converter_techs,vintage)
        * converter_ratedOutput(converter_techs,vintage,commodity));

converter_caps(%selscen%nodesModelToCalc,years,converter_techs,commodity,"lowerLimit")
    $(converter_capacityParam(nodesModelToCalc,years,converter_techs,"unitsLowerLimit") > 0
        and sum(vintage$(converter_usedTech(nodesModelToCalc,years,converter_techs,vintage)
                            and converter_usedCom(converter_techs,vintage,commodity)
                            and converter_ratedOutput(converter_techs,vintage,commodity)), 1))
    = converter_capacityParam(nodesModelToCalc,years,converter_techs,"unitsLowerLimit")
        * smin(vintage$(converter_usedTech(nodesModelToCalc,years,converter_techs,vintage)
                and converter_usedCom(converter_techs,vintage,commodity)
                and converter_ratedOutput(converter_techs,vintage,commodity) > 0), 
            converter_ratedOutput(converter_techs,vintage,commodity));

converter_caps(%selscen%nodesModelToCalc,years,converter_techs,commodity,"upperLimit")
    $(converter_capacityParam(nodesModelToCalc,years,converter_techs,"unitsUpperLimit") < inf
        and sum(vintage$(converter_usedTech(nodesModelToCalc,years,converter_techs,vintage)
                            and converter_usedCom(converter_techs,vintage,commodity)
                            and converter_ratedOutput(converter_techs,vintage,commodity)), 1))
    = converter_capacityParam(nodesModelToCalc,years,converter_techs,"unitsUpperLimit")
        * smax(vintage$(converter_usedTech(nodesModelToCalc,years,converter_techs,vintage)
                and converter_usedCom(converter_techs,vintage,commodity)
                and converter_ratedOutput(converter_techs,vintage,commodity) > 0), 
            converter_ratedOutput(converter_techs,vintage,commodity));


* Write timeseries information

commodity_balance(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,techs,commodity)
    $balance_usedBalance(nodesModelToCalc,yearsToCalc,commodity)
    =
* converter
    sum((converter_techs(techs),vintage,activity)
            $( converter_coefficientProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity,commodity) <> 0
                AND converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) ),
        converter_activity.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity)
            * converter_coefficientProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity,commodity) 
		+ converter_unitsOnline.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
            * converter_coefficient(converter_techs,vintage,activity,commodity,"constant"))

* storages
    + sum((storage_techs(techs),vintage)
            $( storage_sizeParam(storage_techs,vintage,commodity,"size") <> 0
                and storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage) ),
        storage_level.l(timeModelToCalc--1,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
            * (1 + storage_sizeParam(storage_techs,vintage,commodity,"selfdischarge"))
        - storage_level.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity) )

* transport
    + sum((linksModel,transport_techs(techs),vintage)
            $(transport_usedTech(linksModel,yearsToCalc,transport_techs,vintage)
                and linksModelToCalc(linksModel)),
        (   transport_flowAlong.l(timeModelToCalc,linksModel,yearsToCalc,transport_techs,vintage)
                $(transport_incidenceModel(nodesModelToCalc,linksModel) > 0)
          + transport_flowAgainst.l(timeModelToCalc,linksModel,yearsToCalc,transport_techs,vintage) 
                $(transport_incidenceModel(nodesModelToCalc,linksModel) < 0) )
        * transport_coefficient(transport_techs,vintage,commodity,"coefficient"))

    - sum((linksModel,transport_techs(techs),vintage)
            $(transport_usedTech(linksModel,yearsToCalc,transport_techs,vintage)
                and linksModelToCalc(linksModel)),
        (   transport_flowAlong.l(timeModelToCalc,linksModel,yearsToCalc,transport_techs,vintage)
                $(transport_incidenceModel(nodesModelToCalc,linksModel) < 0)
          + transport_flowAgainst.l(timeModelToCalc,linksModel,yearsToCalc,transport_techs,vintage) 
                $(transport_incidenceModel(nodesModelToCalc,linksModel) > 0) )
        * transport_coefficient(transport_techs,vintage,commodity,"coefficient"))
        
    + 0.5 * sum((linksModel,transport_techs(techs),vintage)
            $(transport_usedTech(linksModel,yearsToCalc,transport_techs,vintage)
                AND linksModelToCalc(linksModel)),
        (   transport_flowAlong.l(timeModelToCalc,linksModel,yearsToCalc,transport_techs,vintage)
                $(transport_incidenceModel(nodesModelToCalc,linksModel) <> 0)
          + transport_flowAgainst.l(timeModelToCalc,linksModel,yearsToCalc,transport_techs,vintage) 
                $(transport_incidenceModel(nodesModelToCalc,linksModel) <> 0) )
        * ( transport_coefPerFlow(transport_techs,vintage,commodity,"coefPerFlow")
            + sum(distanceType,
                transport_coefPerDistance(transport_techs,vintage,commodity,distanceType,"coefPerDistance")
                * transport_distanceParam(linksModel,distanceType,"distance"))))

* sourcesink
    + sum(sourcesink_techs(techs)
            $sourcesink_enabled(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity),
        sourcesink_flow.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity))
    ;


* ==== annual commodity sums ====

commodity_balance_annual(%selscen%nodesModelToCalc,yearsToCalc,techs,commodity,"netto")
    = sum(timeModelToCalc,
        commodity_balance(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,techs,commodity));
        
commodity_balance_annual(%selscen%nodesModelToCalc,yearsToCalc,techs,commodity,"positive")
    = sum(timeModelToCalc
            $(commodity_balance(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,techs,commodity) > 0),
        commodity_balance(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,techs,commodity));
        
commodity_balance_annual(%selscen%nodesModelToCalc,yearsToCalc,techs,commodity,"negative")
    = sum(timeModelToCalc
            $(commodity_balance(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,techs,commodity) < 0),
        commodity_balance(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,techs,commodity));
        
commodity_balance_annual(%selscen%nodesModelToCalc,yearsToCalc,techs,commodity,"brutto")
    = commodity_balance_annual(%selscen%nodesModelToCalc,yearsToCalc,techs,commodity,"positive")
        - commodity_balance_annual(%selscen%nodesModelToCalc,yearsToCalc,techs,commodity,"negative");

commodity_balance_annual(%selscen%nodesModelToCalc,yearsToCalc,techs,commodity,"flh")
    $(commodity_balance_annual(%selscen%nodesModelToCalc,yearsToCalc,techs,commodity,"brutto") > 0
        and converter_caps(%selscen%nodesModelToCalc,yearsToCalc,techs,commodity,"total") > 0 )
    = commodity_balance_annual(%selscen%nodesModelToCalc,yearsToCalc,techs,commodity,"brutto")
        / converter_caps(%selscen%nodesModelToCalc,yearsToCalc,techs,commodity,"total");


* ==== transport link information ====

max_transport_coefficient(transport_techs(techs),commodity)
	$(smax(vintage, transport_coefficient(transport_techs,vintage,commodity,"coefficient")) > 0)
	= smax(vintage, transport_coefficient(transport_techs,vintage,commodity,"coefficient"));
	
min_transport_coefficient(transport_techs(techs),commodity)
	$(smin(vintage, transport_coefficient(transport_techs,vintage,commodity,"coefficient")) > 0)
	= smin(vintage, transport_coefficient(transport_techs,vintage,commodity,"coefficient"));

transport_line_caps(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,years,transport_techs(techs),commodity,"build")
    $(sum(vintage$transport_linesBuild.l(linksModel,years,transport_techs,vintage), 1)
        and transport_incidenceModel(nodesModelToCalc,linksModel) < 0
        and transport_incidenceModel(nodesModelToCalc_a,linksModel) > 0)
    = sum(vintage,
        transport_linesBuild.l(linksModel,years,transport_techs,vintage)
        * transport_coefficient(transport_techs,vintage,commodity,"coefficient"));

transport_line_caps(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,years,transport_techs(techs),commodity,"decom")
    $(sum(vintage$transport_linesDecom.l(linksModel,years,transport_techs,vintage), 1)
        and transport_incidenceModel(nodesModelToCalc,linksModel) < 0
        and transport_incidenceModel(nodesModelToCalc_a,linksModel) > 0)
    = sum(vintage,
        transport_linesDecom.l(linksModel,years,transport_techs,vintage)
        * transport_coefficient(transport_techs,vintage,commodity,"coefficient"));

transport_line_caps(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,years,transport_techs(techs),commodity,"total")
    $(sum(vintage$transport_linesTotal.l(linksModel,years,transport_techs,vintage), 1)
        and transport_incidenceModel(nodesModelToCalc,linksModel) < 0
        and transport_incidenceModel(nodesModelToCalc_a,linksModel) > 0)
    = sum(vintage,
        transport_linesTotal.l(linksModel,years,transport_techs,vintage)
        * transport_coefficient(transport_techs,vintage,commodity,"coefficient"));

transport_line_caps(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,years,transport_techs(techs),commodity,"lowerLimit")
    $(transport_linesParam(linksModel,years,transport_techs,'linesLowerLimit') > 0
        and transport_incidenceModel(nodesModelToCalc,linksModel) < 0
        and transport_incidenceModel(nodesModelToCalc_a,linksModel) > 0
        and sum(vintage$(transport_usedTech(linksModel,years,transport_techs,vintage)
                            and transport_coefficient(transport_techs,vintage,commodity,"coefficient")), 1))
    = transport_linesParam(linksModel,years,transport_techs,'linesLowerLimit')
        * smax(vintage$(transport_usedTech(linksModel,years,transport_techs,vintage)
                and transport_coefficient(transport_techs,vintage,commodity,"coefficient")), 
            transport_coefficient(transport_techs,vintage,commodity,"coefficient"));

transport_line_caps(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,years,transport_techs(techs),commodity,"upperLimit")
    $(transport_linesParam(linksModel,years,transport_techs,'linesUpperLimit') < inf
        and transport_incidenceModel(nodesModelToCalc,linksModel) < 0
        and transport_incidenceModel(nodesModelToCalc_a,linksModel) > 0
        and sum(vintage$(transport_usedTech(linksModel,years,transport_techs,vintage)
                            and transport_coefficient(transport_techs,vintage,commodity,"coefficient")), 1))
    = transport_linesParam(linksModel,years,transport_techs,'linesUpperLimit')
        * smax(vintage$(transport_usedTech(linksModel,years,transport_techs,vintage)
                and transport_coefficient(transport_techs,vintage,commodity,"coefficient")), 
            transport_coefficient(transport_techs,vintage,commodity,"coefficient"));

transport_line_flows(%selscen%timeModelToCalc,nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs(techs),commodity)
    $(transport_incidenceModel(nodesModelToCalc,linksModel) < 0
        and transport_incidenceModel(nodesModelToCalc_a,linksModel) > 0)
    = sum(vintage,
        ( transport_flowAlong.l(timeModelToCalc,linksModel,yearsToCalc,transport_techs,vintage)
            - transport_flowAgainst.l(timeModelToCalc,linksModel,yearsToCalc,transport_techs,vintage) )
        * transport_coefficient(transport_techs,vintage,commodity,"coefficient"));

transport_line_flows_annual(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs(techs),commodity,"netto")
    = sum(timeModelToCalc,
        transport_line_flows(%selscen%timeModelToCalc,nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity));

transport_line_flows_annual(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs(techs),commodity,"positive")
    = sum(timeModelToCalc
            $(transport_line_flows(%selscen%timeModelToCalc,nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity) > 0),
        transport_line_flows(%selscen%timeModelToCalc,nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity));

transport_line_flows_annual(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs(techs),commodity,"negative")
    = sum(timeModelToCalc
            $(transport_line_flows(%selscen%timeModelToCalc,nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity) < 0),
        transport_line_flows(%selscen%timeModelToCalc,nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity));

transport_line_flows_annual(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs(techs),commodity,"brutto")
    = transport_line_flows_annual(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity,"positive")
        - transport_line_flows_annual(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity,"negative");

transport_line_flows_annual(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs(techs),commodity,"flh")
    $(transport_line_flows_annual(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity,"brutto") > 0
        and transport_line_caps(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity,"total") > 0)
    = transport_line_flows_annual(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity,"brutto")
        / transport_line_caps(%selscen%nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity,"total");



* ==== storage information ====

storage_caps(%selscen%nodesModelToCalc,years,storage_techs(techs),commodity,"build")
    $(sum(vintage$storage_unitsBuild.l(nodesModelToCalc,years,storage_techs,vintage), 1)
        and balance_usedStorage(nodesModelToCalc,years,commodity))
    = sum(vintage,
        storage_unitsBuild.l(nodesModelToCalc,years,storage_techs,vintage)
        * storage_sizeParam(storage_techs,vintage,commodity,"size"));

storage_caps(%selscen%nodesModelToCalc,years,storage_techs(techs),commodity,"decom")
    $(sum(vintage$storage_unitsDecom.l(nodesModelToCalc,years,storage_techs,vintage), 1)
        and balance_usedStorage(nodesModelToCalc,years,commodity))
    = sum(vintage,
        storage_unitsDecom.l(nodesModelToCalc,years,storage_techs,vintage)
        * storage_sizeParam(storage_techs,vintage,commodity,"size"));

storage_caps(%selscen%nodesModelToCalc,years,storage_techs(techs),commodity,"total")
    $(sum(vintage$storage_unitsTotal.l(nodesModelToCalc,years,storage_techs,vintage), 1)
        and balance_usedStorage(nodesModelToCalc,years,commodity))
    = sum(vintage,
        storage_unitsTotal.l(nodesModelToCalc,years,storage_techs,vintage)
        * storage_sizeParam(storage_techs,vintage,commodity,"size"));
		
storage_caps(nodesModelToCalc,years,storage_techs(techs),commodity,"total_degraded")
    $(sum(vintage$storage_unitsTotal.l(nodesModelToCalc,years,storage_techs,vintage), 1)
        and balance_usedStorage(nodesModelToCalc,years,commodity)
		and (smin(vintage, storage_techParam(storage_techs,vintage,"capacityDecayYear")) > 0 or sum(vintage, storage_techParam(storage_techs,vintage,"useChargeDecay"))))
    = sum((decay_states,yearsCom,vintage), (storage_decayParam(storage_techs,vintage,decay_states,"remainingCapacity")
                                    - (years.val - yearsCom.val) * storage_techParam(storage_techs,vintage,"capacityDecayYear"))
									* storage_unitsStateTracker.l(nodesModelToCalc,years,yearsCom,storage_techs,vintage,decay_states)
									* storage_sizeParam(storage_techs,vintage,commodity,"size"));

storage_caps(%selscen%nodesModelToCalc,years,storage_techs,commodity,"lowerLimit")
    $(storage_reservoirParam(nodesModelToCalc,years,storage_techs,"unitsLowerLimit") > 0
        and sum(vintage$(storage_usedTech(nodesModelToCalc,years,storage_techs,vintage)
                            and storage_usedCom(storage_techs,vintage,commodity)
                            and storage_sizeParam(storage_techs,vintage,commodity,"size")), 1))
    = storage_reservoirParam(nodesModelToCalc,years,storage_techs,"unitsLowerLimit")
        * smin(vintage$(storage_usedTech(nodesModelToCalc,years,storage_techs,vintage)
                and storage_usedCom(storage_techs,vintage,commodity)
                and storage_sizeParam(storage_techs,vintage,commodity,"size") > 0), 
            storage_sizeParam(storage_techs,vintage,commodity,"size"));

storage_caps(%selscen%nodesModelToCalc,years,storage_techs,commodity,"lowerLimit")
    $(storage_reservoirParam(nodesModelToCalc,years,storage_techs,"unitsUpperLimit") < inf
        and sum(vintage$(storage_usedTech(nodesModelToCalc,years,storage_techs,vintage)
                            and storage_usedCom(storage_techs,vintage,commodity)
                            and storage_sizeParam(storage_techs,vintage,commodity,"size")), 1))
    = storage_reservoirParam(nodesModelToCalc,years,storage_techs,"unitsUpperLimit")
        * smax(vintage$(storage_usedTech(nodesModelToCalc,years,storage_techs,vintage)
                and storage_usedCom(storage_techs,vintage,commodity)
                and storage_sizeParam(storage_techs,vintage,commodity,"size") > 0), 
            storage_sizeParam(storage_techs,vintage,commodity,"size"));

<<<<<<< HEAD:model/methods_postcalc.gms
parameter storage_flows(timeModel,nodesModel,years,techs,commodity);
storage_flows(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs(techs),commodity)
=======
storage_flows(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs(techs),commodity)
>>>>>>> master:model/methods_postcalc_def.gms
    $balance_usedStorage(nodesModelToCalc,yearsToCalc,commodity)
    = sum(vintage,
        storage_level.l(timeModelToCalc--1,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
            * (1 + storage_sizeParam(storage_techs,vintage,commodity,"selfdischarge")) 
        - storage_level.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity) );

storage_level_out(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs(techs),commodity)
    $balance_usedStorage(nodesModelToCalc,yearsToCalc,commodity)
    = sum(vintage,
        storage_level.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity));

storage_flows_annual(%selscen%nodesModelToCalc,yearsToCalc,storage_techs(techs),commodity,"netto")
    = sum(timeModelToCalc,
        storage_flows(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,commodity));

storage_flows_annual(%selscen%nodesModelToCalc,yearsToCalc,storage_techs(techs),commodity,"positive")
    = sum(timeModelToCalc
            $(storage_flows(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,commodity) > 0),
        storage_flows(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,commodity));

storage_flows_annual(%selscen%nodesModelToCalc,yearsToCalc,storage_techs(techs),commodity,"negative")
    = sum(timeModelToCalc
            $(storage_flows(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,commodity) < 0),
        storage_flows(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,commodity));

storage_flows_annual(%selscen%nodesModelToCalc,yearsToCalc,storage_techs(techs),commodity,"brutto")
    = storage_flows_annual(%selscen%nodesModelToCalc,yearsToCalc,storage_techs,commodity,"positive")
        + storage_flows_annual(%selscen%nodesModelToCalc,yearsToCalc,storage_techs,commodity,"negative");

storage_flows_annual(%selscen%nodesModelToCalc,yearsToCalc,storage_techs(techs),commodity,"flh")
    $(storage_flows_annual(%selscen%nodesModelToCalc,yearsToCalc,storage_techs,commodity,"brutto") > 0
        and storage_caps(%selscen%nodesModelToCalc,yearsToCalc,storage_techs,commodity,"total") > 0)
    = storage_flows_annual(%selscen%nodesModelToCalc,yearsToCalc,storage_techs,commodity,"brutto")
        / storage_caps(%selscen%nodesModelToCalc,yearsToCalc,storage_techs,commodity,"total");



* ==== accounting information (active/non-active indicators) ====

* Detailed accounting includes indicators per model node and technology
indicator_accounting_detailed(%selscen%indicator,nodesModelToCalc,yearsToCalc,techs)
    =
* == converters ==
    sum ((converter_techs(techs),vintage)
                $(converter_availTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
                    and accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"useAnnuity") = 0),
        converter_unitsBuild.l(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        * accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitBuild"))
        
    + sum ((years_a,converter_techs(techs),vintage)
                $(converter_availTech(nodesModelToCalc,years_a,converter_techs,vintage)
                    and accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"useAnnuity") = 1
                    and years_a.val + accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"amorTime") > yearsToCalc.val 
                    and years_a.val <= yearsToCalc.val ),
        converter_unitsBuild.l(nodesModelToCalc,years_a,converter_techs,vintage)
        * accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitBuild") 
        * accounting_annuityFactor_converter(indicator,nodesModelToCalc,converter_techs,vintage) )

    + sum ((converter_techs(techs),vintage)
                $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage),
        converter_unitsDecom.l(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        * accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitDecom")

        + converter_unitsTotal.l(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        * accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitTotal") )
        
    + sum ((timeModelToCalc,converter_techs(techs),vintage,activity)
                $converter_usedTechAct(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity),
        converter_activity.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity)
        * accounting_converterActivity(indicator,nodesModelToCalc,converter_techs,vintage,activity,"perActivity") )
        
    + sum ((timeModelToCalc,converter_techs(techs),vintage)
                $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage),
        converter_unitStartups.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        * accounting_converterStartup(indicator,nodesModelToCalc,converter_techs,vintage,"perStartup") )

    + sum ((timeModelToCalc,converter_techs(techs),vintage)
                $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage),
        converter_rampPos.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        * (accounting_converterStartup(indicator,nodesModelToCalc,converter_techs,vintage,"perRamp")
            + accounting_converterStartup(indicator,nodesModelToCalc,converter_techs,vintage,"perRampPos"))

        + converter_rampNeg.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        * (accounting_converterStartup(indicator,nodesModelToCalc,converter_techs,vintage,"perRamp")
            + accounting_converterStartup(indicator,nodesModelToCalc,converter_techs,vintage,"perRampNeg")))

* == storage ==
    + sum ((storage_techs(techs),vintage)
                $(storage_availTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
                    and accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"useAnnuity") = 0),
        storage_unitsBuild.l(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
        * accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"perUnitBuild") )
        
    + sum ((years_a,storage_techs(techs),vintage)
                $(storage_availTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
                    and accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"useAnnuity") = 1
                    and years_a.val + accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"amorTime") > yearsToCalc.val 
                    and years_a.val <= yearsToCalc.val ),
        storage_unitsBuild.l(nodesModelToCalc,years_a,storage_techs,vintage)
        * accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"perUnitBuild") 
        * accounting_annuityFactor_storage(indicator,nodesModelToCalc,storage_techs,vintage) )
        
    + sum ((storage_techs(techs),vintage)
                $storage_usedTech(nodesModelToCalc,yearsToCalc,storage_techs,vintage),
        storage_unitsDecom.l(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
        * accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"perUnitDecom")
    
        + storage_unitsTotal.l(nodesModelToCalc,yearsToCalc,storage_techs,vintage)
        * accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"perUnitTotal") )
    
* == transport ==
    + sum ((linksModel,transport_techs(techs),vintage)
                $(transport_availTech(linksModel,yearsToCalc,transport_techs,vintage)
                    and linksModelToCalc(linksModel)
                    and transport_incidenceModel(nodesModelToCalc,linksModel) <> 0 
                    and accounting_transportLines(indicator,linksModel,transport_techs,vintage,"useAnnuity") = 0),
        0.5
        * transport_linesBuild.l(linksModel,yearsToCalc,transport_techs,vintage)
        * accounting_transportLines(indicator,linksModel,transport_techs,vintage,"perLineBuild") )

    + sum ((linksModel,years_a,transport_techs(techs),vintage)
                $(transport_availTech(linksModel,yearsToCalc,transport_techs,vintage)
                    and linksModelToCalc(linksModel)
                    and transport_incidenceModel(nodesModelToCalc,linksModel) <> 0 
                    and accounting_transportLines(indicator,linksModel,transport_techs,vintage,"useAnnuity") = 1
                    and years_a.val + accounting_transportLines(indicator,linksModel,transport_techs,vintage,"amorTime") > yearsToCalc.val 
                    and years_a.val <= yearsToCalc.val ),
        0.5
        * transport_linesBuild.l(linksModel,years_a,transport_techs,vintage)
        * accounting_transportLines(indicator,linksModel,transport_techs,vintage,"perLineBuild") 
        * accounting_annuityFactor_transportLines(indicator,linksModel,transport_techs,vintage) )

    + sum ((linksModel,transport_techs(techs),vintage,distanceType)
                $(transport_availTech(linksModel,yearsToCalc,transport_techs,vintage)
                    and linksModelToCalc(linksModel)
                    and transport_incidenceModel(nodesModelToCalc,linksModel) <> 0 
                    and accounting_transportLines(indicator,linksModel,transport_techs,vintage,"useAnnuity") = 0 ),
        0.5
        * transport_linesBuild.l(linksModel,yearsToCalc,transport_techs,vintage)
        * transport_distanceParam(linksModel,distanceType,"distance")
        * accounting_transportDistance(indicator,linksModel,transport_techs,vintage,distanceType,"perDistanceBuild") )

    + sum ((linksModel,years_a,transport_techs(techs),vintage,distanceType)
                $(transport_availTech(linksModel,yearsToCalc,transport_techs,vintage)
                    and linksModelToCalc(linksModel)
                    and transport_incidenceModel(nodesModelToCalc,linksModel) <> 0 
                    and accounting_transportDistance(indicator,linksModel,transport_techs,vintage,distanceType,"useAnnuity") = 1 
                    and years_a.val + accounting_transportDistance(indicator,linksModel,transport_techs,vintage,distanceType,"amorTime") > yearsToCalc.val 
                    and years_a.val <= yearsToCalc.val ),
        0.5
        * transport_linesBuild.l(linksModel,years_a,transport_techs,vintage)
        * transport_distanceParam(linksModel,distanceType,"distance")
        * accounting_transportDistance(indicator,linksModel,transport_techs,vintage,distanceType,"perDistanceBuild") 
        * accounting_annuityFactor_transportDistance(indicator,linksModel,transport_techs,vintage,distanceType) )

    + sum ((linksModel,transport_techs(techs),vintage)
                $(transport_usedTech(linksModel,yearsToCalc,transport_techs,vintage)
                    and linksModelToCalc(linksModel)
                    and transport_incidenceModel(nodesModelToCalc,linksModel) <> 0 ),
        0.5
        * transport_linesDecom.l(linksModel,yearsToCalc,transport_techs,vintage)
        * accounting_transportLines(indicator,linksModel,transport_techs,vintage,"perLineDecom") 
        
        + 0.5
        * transport_linesTotal.l(linksModel,yearsToCalc,transport_techs,vintage)
        * accounting_transportLines(indicator,linksModel,transport_techs,vintage,"perLineTotal") 
                   
        + 0.5
        * sum (distanceType,
            transport_linesDecom.l(linksModel,yearsToCalc,transport_techs,vintage)
            * transport_distanceParam(linksModel,distanceType,"distance")
            * accounting_transportDistance(indicator,linksModel,transport_techs,vintage,distanceType,"perDistanceDecom")
            
            + transport_linesTotal.l(linksModel,yearsToCalc,transport_techs,vintage)
            * transport_distanceParam(linksModel,distanceType,"distance")
            * accounting_transportDistance(indicator,linksModel,transport_techs,vintage,distanceType,"perDistanceTotal")) 

        + 0.5
        * sum (timeModelToCalc, 
            transport_flowAlong.l(timeModelToCalc,linksModel,yearsToCalc,transport_techs,vintage)
            * ( accounting_transportLines(indicator,linksModel,transport_techs,vintage,"perFlow")
                + accounting_transportLines(indicator,linksModel,transport_techs,vintage,"perFlowAlong"))
            
            + transport_flowAgainst.l(timeModelToCalc,linksModel,yearsToCalc,transport_techs,vintage)
            * ( accounting_transportLines(indicator,linksModel,transport_techs,vintage,"perFlow")
                + accounting_transportLines(indicator,linksModel,transport_techs,vintage,"perFlowAgainst")))

        + 0.5
        * sum ((timeModelToCalc, distanceType), 
            transport_flowAlong.l(timeModelToCalc,linksModel,yearsToCalc,transport_techs,vintage)
            * transport_distanceParam(linksModel,distanceType,"distance")
            * (accounting_transportDistance(indicator,linksModel,transport_techs,vintage,distanceType,"perFlow")
                + accounting_transportDistance(indicator,linksModel,transport_techs,vintage,distanceType,"perFlowAlong"))
            
            + transport_flowAgainst.l(timeModelToCalc,linksModel,yearsToCalc,transport_techs,vintage)
            * transport_distanceParam(linksModel,distanceType,"distance")
            * (accounting_transportDistance(indicator,linksModel,transport_techs,vintage,distanceType,"perFlow")
                + accounting_transportDistance(indicator,linksModel,transport_techs,vintage,distanceType,"perFlowAgainst"))))
    

* == sources / sinks ==
    + sum ((timeModelToCalc,sourcesink_techs(techs),commodity)
            $sourcesink_enabled(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity),
        sourcesink_flow.l(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
        * accounting_sourcesinkFlow(indicator,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity,"perFlow"))
    ;


* Full set of main indicators
indicator_accounting(%selscen%accNodesModel,accYears,indicator)
    $sum((accNodesModel_a,accYears_a,indicator_a)
            $compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a), 1)
    =
* Direct indicators
*    accounting_indicator.l(accNodesModel,accYears,indicator)
*        $variableIndicators(accNodesModel,accYears,indicator)
    
*    + sum((nodesModelToCalc,yearsToCalc,techs)
*        $(sameas(accNodesModel, nodesModelToCalc)
*                and sameas(accYears, yearsToCalc)),
*            indicator_accounting_detailed(%selscen%indicator,nodesModelToCalc,yearsToCalc,techs))

* Indirect indicators
    + sum((accNodesModel_a,accYears_a,indicator_a)
            $(compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)),
        compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        * accounting_indicator.l(accNodesModel_a,accYears_a,indicator_a)
            $variableIndicators(accNodesModel_a,accYears_a,indicator_a))

    + sum((accNodesModel_a,accYears_a,indicator_a)
            $(compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)),
        compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        * (yearFactor(accNodesModel_a,accYears_a,indicator_a)$(sameas(accYears,"horizon"))
            + 1$(not sameas(accYears,"horizon")))
        * (sum((nodesModelToCalc,yearsToCalc,techs)
                $(sameas(accNodesModel_a, nodesModelToCalc)
                    and sameas(accYears_a, yearsToCalc)),
                indicator_accounting_detailed(%selscen%indicator_a,nodesModelToCalc,yearsToCalc,techs))))
    ;

* Reporting of line specific accounting indicators required for retrofitting
indicator_accounting_links(%selscen%indicator,nodesModelToCalc,nodesModelToCalc_a,linksModelToCalc,yearsToCalc,techs)
    $(transport_incidenceModel(nodesModelToCalc,linksModelToCalc) < 0
        and transport_incidenceModel(nodesModelToCalc_a,linksModelToCalc) > 0)
    =
    sum ((transport_techs(techs),vintage)
                $(transport_availTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
                    and accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"useAnnuity") = 0),
        transport_linesBuild.l(linksModelToCalc,yearsToCalc,transport_techs,vintage)
        * accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perLineBuild") )

    + sum ((years_a,transport_techs(techs),vintage)
                $(transport_availTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
                    and accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"useAnnuity") = 1
                    and years_a.val + accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"amorTime") > yearsToCalc.val 
                    and years_a.val <= yearsToCalc.val ),
        transport_linesBuild.l(linksModelToCalc,years_a,transport_techs,vintage)
        * accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perLineBuild") 
        * accounting_annuityFactor_transportLines(indicator,linksModelToCalc,transport_techs,vintage) )

    + sum ((transport_techs(techs),vintage,distanceType)
                $(transport_availTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
                    and accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"useAnnuity") = 0 ),
        transport_linesBuild.l(linksModelToCalc,yearsToCalc,transport_techs,vintage)
        * transport_distanceParam(linksModelToCalc,distanceType,"distance")
        * accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"perDistanceBuild") )

    + sum ((years_a,transport_techs(techs),vintage,distanceType)
                $(transport_availTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
                    and accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"useAnnuity") = 1 
                    and years_a.val + accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"amorTime") > yearsToCalc.val 
                    and years_a.val <= yearsToCalc.val ),
        transport_linesBuild.l(linksModelToCalc,years_a,transport_techs,vintage)
        * transport_distanceParam(linksModelToCalc,distanceType,"distance")
        * accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"perDistanceBuild") 
        * accounting_annuityFactor_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType) )

    + sum ((transport_techs(techs),vintage)
                $(transport_usedTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)),
        transport_linesDecom.l(linksModelToCalc,yearsToCalc,transport_techs,vintage)
        * accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perLineDecom") 
        
        + transport_linesTotal.l(linksModelToCalc,yearsToCalc,transport_techs,vintage)
        * accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perLineTotal") 
                   
        + sum (distanceType,
            transport_linesDecom.l(linksModelToCalc,yearsToCalc,transport_techs,vintage)
            * transport_distanceParam(linksModelToCalc,distanceType,"distance")
            * accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"perDistanceDecom")
            
            + transport_linesTotal.l(linksModelToCalc,yearsToCalc,transport_techs,vintage)
            * transport_distanceParam(linksModelToCalc,distanceType,"distance")
            * accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"perDistanceTotal")) 
            
        + sum (timeModelToCalc, 
            transport_flowAlong.l(timeModelToCalc,linksModelToCalc,yearsToCalc,transport_techs,vintage)
            * ( accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perFlow")
                + accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perFlowAlong"))
            
            + transport_flowAgainst.l(timeModelToCalc,linksModelToCalc,yearsToCalc,transport_techs,vintage)
            * ( accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perFlow")
                + accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"perFlowAgainst"))) 

        + sum ((timeModelToCalc, distanceType), 
            transport_flowAlong.l(timeModelToCalc,linksModelToCalc,yearsToCalc,transport_techs,vintage)
            * transport_distanceParam(linksModelToCalc,distanceType,"distance")
            * (accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"perFlow")
                + accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"perFlowAlong"))
            
            + transport_flowAgainst.l(timeModelToCalc,linksModelToCalc,yearsToCalc,transport_techs,vintage)
            * transport_distanceParam(linksModelToCalc,distanceType,"distance")
            * (accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"perFlow")
                + accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"perFlowAgainst")))
    );


* ==== get marginal information ====
marginals_sourcesink_profile(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs(techs),commodity)
    $( sourcesink_flow.m(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) <> 0 )
    =
    sourcesink_flow.m(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity);

marginals_sourcesink_sum(%selscen%nodesModelToCalc,yearsToCalc,sourcesink_techs(techs),commodity)
    $( ( Eq_sourcesink_useLowerSum.m(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
        + Eq_sourcesink_useUpperSum.m(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
        + Eq_sourcesink_useFixedSum.m(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) ) <> Eps )
    =
    ( Eq_sourcesink_useLowerSum.m(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
    + Eq_sourcesink_useUpperSum.m(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
    + Eq_sourcesink_useFixedSum.m(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) );

marginals_indicator_bounds(%selscen%accNodesModel,accYears,indicator)
    $( accounting_indicator.m(accNodesModel,accYears,indicator) <> 0 )
    =
    accounting_indicator.m(accNodesModel,accYears,indicator);


* ==== R2A postcalc information ====
r2a_has_converter_cost(indicator,nodesModelToCalc,yearsToCalc,converter_techs(techs),vintage,commodity)
    = (sum(activity$(accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitBuild")
                or accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitDecom")
                or accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitTotal")
                or accounting_converterActivity(indicator,nodesModelToCalc,converter_techs,vintage,activity,"perActivity")), 1)
        and converter_ratedOutput(converter_techs,vintage,commodity) <> 0);

r2a_annuity_cost_converter(indicator,nodesModelToCalc,yearsToCalc,converter_techs(techs),vintage,commodity)
    $r2a_has_converter_cost(indicator,nodesModelToCalc,yearsToCalc,techs,vintage,commodity)
    =
    ( accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitBuild")
        * accounting_annuityFactor_converter(indicator,nodesModelToCalc,converter_techs,vintage)
    + accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitDecom")
    + accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitTotal")
    + sum ((timeModelToCalc,activity)
                $(converter_usedTechAct(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity)),
        accounting_converterActivity(indicator,nodesModelToCalc,converter_techs,vintage,activity,"perActivity")) 
    ) / converter_ratedOutput(converter_techs,vintage,commodity)
    ;

r2a_spec_cost_converter(indicator,nodesModelToCalc,yearsToCalc,converter_techs(techs),vintage,commodity)
    $r2a_has_converter_cost(indicator,nodesModelToCalc,yearsToCalc,techs,vintage,commodity)
    =
    ( accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitBuild")
    + accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitDecom")
    + accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"perUnitTotal")
    + sum ((timeModelToCalc,activity)
                $(converter_usedTechAct(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity)),
        accounting_converterActivity(indicator,nodesModelToCalc,converter_techs,vintage,activity,"perActivity")) 
    ) / converter_ratedOutput(converter_techs,vintage,commodity)
    ;

r2a_spec_cost_fuel(indicator,nodesModelToCalc,yearsToCalc,sourcesink_techs(techs),commodity)
    $sourcesink_enabled(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
    =
    accounting_sourcesinkFlow(indicator,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity,"perFlow")
    ;

r2a_spec_cost_indicator(indicator,indicator_a,accNodesModel,accYears)
    $(accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,"perIndicator") <> 0)
    =
    accounting_perIndicator(indicator,indicator_a,accNodesModel,accYears,"perIndicator");

r2a_converter_efficiencies(converter_techs(techs),vintage,activity,commodity,commodity_a)
    $(converter_coefficient(converter_techs,vintage,activity,commodity,"coefficient") < 0
        and converter_coefficient(converter_techs,vintage,activity,commodity_a,"coefficient") > 0)
    =
    - converter_coefficient(converter_techs,vintage,activity,commodity_a,"coefficient")
    / converter_coefficient(converter_techs,vintage,activity,commodity,"coefficient")
    ;

r2a_converter_avail_factor(nodesModelToCalc,yearsToCalc,converter_techs(techs),vintage)
    $(converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        and not converter_activity_hasProfile(nodesModelToCalc,yearsToCalc,converter_techs,"upper"))
    = 
    converter_techParam(converter_techs,vintage,"activityUpperLimit");

r2a_converter_avail_profile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs(techs),vintage)
    $(converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        and converter_activity_hasProfile(nodesModelToCalc,yearsToCalc,converter_techs,"upper"))
    =
    converter_activityProfile(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,"upper");


* ==== round time series to reduce size of gdx ====

commodity_balance(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,techs,commodity)
    $commodity_balance(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,techs,commodity)
    = round(commodity_balance(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,techs,commodity), 6);

transport_line_flows(%selscen%timeModelToCalc,nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity)
    $transport_line_flows(%selscen%timeModelToCalc,nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity)
    = round(transport_line_flows(%selscen%timeModelToCalc,nodesModelToCalc,nodesModelToCalc_a,linksModel,yearsToCalc,transport_techs,commodity), 6);

<<<<<<< HEAD:model/methods_postcalc.gms
marginals_sourcesink_profile(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
    $marginals_sourcesink_profile(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
    = round(marginals_sourcesink_profile(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity), 6);


$onVerbatim
execute_unload "%resultdir%/%resultfile%.gdx"
    converter_caps,
$iftheni.gdx_mipconverter %gdx_mipconverter%==1
    converter_unitsOnline,
    converter_unitsUsingActivity_MIP,
    converter_activity,
    converter_unitStartups
$endif.gdx_mipconverter
$iftheni.gdx_mipstorage %gdx_mipstorage%==1
    storage_unitsStateTracker,
	storage_unitsStateTrackerDecom,
	storage_levelPerAge,
	storage_chargePerAge,
    storage_unitsSoC,
    storage_unitsBuild,
    storage_unitsDecom,
$endif.gdx_mipstorage
    commodity_balance,
    commodity_balance_annual,
    indicator_accounting,
    indicator_accounting_detailed,
    indicator_accounting_links,
    transport_line_caps,
    transport_line_flows,
    transport_line_flows_annual,
    storage_caps, 
    storage_flows,
    storage_level_out,
    storage_flows_annual,
    marginals_sourcesink_profile,
    marginals_sourcesink_sum,
    marginals_indicator_bounds,
    r2a_annuity_cost_converter,
    r2a_spec_cost_converter,
    r2a_spec_cost_fuel,
    r2a_converter_efficiencies,
    r2a_converter_avail_factor,
    r2a_converter_avail_profile,
    r2a_spec_cost_indicator
    ;

$endif.postcalc
$offVerbatim
=======
marginals_sourcesink_profile(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
    $marginals_sourcesink_profile(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
    = round(marginals_sourcesink_profile(%selscen%timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity), 6);

$endif.postcalc
>>>>>>> master:model/methods_postcalc_def.gms
