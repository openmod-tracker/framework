* SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
* SPDX-License-Identifier: BSD-3-Clause
* // # Output data
* // This is the reference data model of the REMix output.
$onVerbatim
$ifthene.run_postcalc %run_postcalc%

$if not set resultdir        $setglobal resultdir               %gams.workdir%%system.dirsep%results
$if not set resultfile       $setglobal resultfile              remix
$if not set gdx_roundts      $setglobal gdx_roundts             1
$if not set gdx_mipconverter $setglobal gdx_mipconverter        0
$if not set gdx_mipstorage   $setglobal gdx_mipstorage          0
$if not set gdx_r2a          $setglobal gdx_r2a                 0

$if not dexist %resultdir% put_utility 'exec' / 'mkdir -p %resultdir%'

set capType / "build", "decom", "total", "lowerLimit", "upperLimit", "total_degraded" /;
set balanceType / "netto", "brutto", "positive", "negative", "flh" /
set r2a_has_converter_cost(indicator,nodesModel,years,techs,vintage,commodity);

parameter indicator_accounting(%scenidx%accNodesModel,accYears,indicator) "Aggregated indicator accounting." ;
parameter indicator_accounting_ref(%scenidx%accNodesModel,accYears,indicator) "Indicator accounting optimization levels." ;
parameter indicator_accounting_comp(%scenidx%accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a) "Indicator accounting with other indicator composition" ;
parameter indicator_accounting_detailed(%scenidx%indicator,nodesModel,years,techs) "Indicator accounting with technological composition" ;
parameter indicator_accounting_links(%scenidx%indicator,nodesModel,nodesModel_a,linksModel,years,techs) "Indicator accounting of transport technologies" ;

parameter converter_ratedInput(techs,vintage,commodity);
parameter converter_ratedOutput(techs,vintage,commodity);
parameter converter_ratedOutput_min(nodesModel,years,techs,commodity);
parameter converter_ratedOutput_max(nodesModel,years,techs,commodity);
parameter converter_caps(%scenidx%accNodesModel,accYears,techs,commodity,capType) "Converter capacities (aggregated total)" ;
parameter converter_caps_ext(%scenidx%accNodesModel,nodesModel,accYears,years,techs,vintage,commodity,capType);
parameter converter_units(%scenidx%accNodesModel,accYears,techs,vintage,capType) "Converter units" ;
parameter converter_units_ext(%scenidx%accNodesModel,nodesModel,accYears,years,techs,vintage,capType);

parameter max_transport_coefficient(techs,commodity);
parameter min_transport_coefficient(techs,commodity);
parameter transport_line_caps(%scenidx%nodesModel_start,nodesModel_end,linksModel,years,techs,commodity,capType) "Aggregated line capacities" ;
parameter transport_line_flows(%scenidx%timeModel,nodesModel_start,nodesModel_end,linksModel,years,techs,commodity) "Hourly line flows" ;
parameter transport_line_flows_annual(%scenidx%nodesModel_start,nodesModel_end,linksModel,years,techs,commodity,balanceType) "Aggregated line flows" ;
parameter transport_line_losses(%scenidx%timeModel,nodesModel_start,nodesModel_end,linksModel,years,techs,commodity) "Hourly line losses" ;
parameter transport_line_losses_annual(%scenidx%nodesModel_start,nodesModel_end,linksModel,years,techs,commodity,balanceType) "Aggregated line losses" ;

parameter storage_size_max(nodesModel,years,techs,commodity);
parameter storage_size_min(nodesModel,years,techs,commodity);
parameter storage_caps(%scenidx%accNodesModel,accYears,techs,commodity,capType) "Aggregated storage capacities" ;
parameter storage_caps_ext(%scenidx%accNodesModel,nodesModel,accYears,years,techs,vintage,commodity,capType);
parameter storage_level_out(%scenidx%timeModel,accNodesModel,accYears,techs,commodity) "Storage Level per time step" ;
parameter storage_level_out_ext(%scenidx%timeModel,accNodesModel,nodesModel,accYears,years,techs,vintage,commodity);
parameter storage_flows(%scenidx%timeModel,accNodesModel,accYears,techs,commodity) "Storage flows per time step" ;
parameter storage_flows_ext(%scenidx%timeModel,accNodesModel,nodesModel,accYears,years,techs,vintage,commodity);
parameter storage_flows_annual(%scenidx%accNodesModel,accYears,techs,commodity,balanceType) "Aggregated storage flows" ;
parameter storage_losses_out(%scenidx%timeModel,accNodesModel,accYears,techs,commodity) "Storage losses per time step" ;
parameter storage_losses_annual(%scenidx%accNodesModel,accYears,techs,commodity,balanceType) "Aggregated storage losses" ;


parameter commodity_balance(%scenidx%timeModel,accNodesModel,accYears,techs,commodity) "Commodity balances per model hour" ;
parameter commodity_balance_ext(%scenidx%timeModel,accNodesModel,nodesModel,accYears,years,techs,vintage,commodity);
parameter commodity_balance_annual(%scenidx%accNodesModel,accYears,techs,commodity,balanceType) "Aggregated commodity balances" ;

parameter marginals_sourcesink_profile(%scenidx%timeModel,nodesModel,years,techs,commodity) "Source and sink flow marginal values";
parameter marginals_sourcesink_sum(%scenidx%nodesModel,years,techs,commodity) "Annual source and sink flow marginal values";
parameter marginals_indicator_bounds(%scenidx%accNodesModel,accYears,indicator) "Accounting indicator marginals" ;

parameter r2a_annuity_cost_converter(indicator,accNodesModel,accYears,techs,vintage,commodity);
parameter r2a_spec_cost_converter(indicator,accNodesModel,accYears,techs,vintage,commodity);
parameter r2a_spec_cost_fuel(indicator,accNodesModel,accYears,techs,commodity);
parameter r2a_spec_cost_indicator(indicator,indicator_a,accNodesModel,accYears);
parameter r2a_converter_efficiencies(techs,vintage,activity,commodity,commodity_a);
parameter r2a_converter_avail_factor(accNodesModel,accYears,techs,vintage);
parameter r2a_converter_avail_profile(timeModel,accNodesModel,accYears,techs,commodity,pc_converter_activityProfile);
parameter r2a_converter_avail_profile_ext(timeModel,accNodesModel,nodesModel,accYears,years,techs,vintage,commodity,pc_converter_activityProfile);
parameter r2a_storage_e2p(%scenidx%accNodesModel,accYears,techs,vintage,commodity,capType);
parameter r2a_storage_selfdischarge(accNodesModel,accYears,techs,vintage,commodity);

$endif.run_postcalc
$offVerbatim