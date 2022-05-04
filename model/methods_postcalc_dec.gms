* SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
* SPDX-License-Identifier: BSD-3-Clause


$onVerbatim
$ifthene.postcalc %postcalc%

$if not set resultdir        $setglobal resultdir               %gams.workdir%%system.dirsep%results
$if not set resultfile       $setglobal resultfile              miso
$if not set gdx_mipconverter $setglobal gdx_mipconverter        0
$if not set gdx_mipstorage   $setglobal gdx_mipstorage          0

$if not dexist %resultdir% $ifi "%system.fileSys%"=="msnt" execute "mkdir %resultdir%"
$if not dexist %resultdir% $ifi "%system.fileSys%"=="unix" execute "mkdir -p %resultdir%"

set capType / "build", "decom", "total", "lowerLimit", "upperLimit", "total_degraded" /;
set balanceType / "netto", "brutto", "positive", "negative", "flh" /
set r2a_has_converter_cost(indicator,nodesModel,years,techs,vintage,commodity);


parameter converter_ratedInput(techs,vintage,commodity);
parameter converter_ratedOutput(techs,vintage,commodity);
parameter converter_caps(%scenidx%nodesModel,years,techs,commodity,capType);
parameter commodity_balance(%scenidx%timeModel,nodesModel,years,techs,commodity);
parameter commodity_balance_annual(%scenidx%nodesModel,years,techs,commodity,balanceType);

parameter max_transport_coefficient(techs,commodity);
parameter min_transport_coefficient(techs,commodity);

parameter transport_line_caps(%scenidx%nodesModel,nodesModel_a,linksModel,years,techs,commodity,capType);
parameter transport_line_flows(%scenidx%timeModel,nodesModel,nodesModel_a,linksModel,years,techs,commodity);
parameter transport_line_flows_annual(%scenidx%nodesModel,nodesModel_a,linksModel,years,techs,commodity,balanceType);

parameter storage_caps(%scenidx%nodesModel,years,techs,commodity,capType);
parameter storage_flows(%scenidx%timeModel,nodesModel,years,techs,commodity);
parameter storage_level_out(%scenidx%timeModel,nodesModel,years,techs,commodity);
parameter storage_flows_annual(%scenidx%nodesModel,years,techs,commodity,balanceType);

parameter indicator_accounting(%scenidx%accNodesModel,accYears,indicator);
parameter indicator_accounting_detailed(%scenidx%indicator,nodesModel,years,techs);
parameter indicator_accounting_links(%scenidx%indicator,nodesModel,nodesModel_a,linksModel,years,techs);

parameter marginals_sourcesink_profile(%scenidx%timeModel,nodesModel,years,techs,commodity);
parameter marginals_sourcesink_sum(%scenidx%nodesModel,years,techs,commodity);
parameter marginals_indicator_bounds(%scenidx%accNodesModel,accYears,indicator);

parameter r2a_annuity_cost_converter(indicator,nodesModel,years,techs,vintage,commodity);
parameter r2a_spec_cost_converter(indicator,nodesModel,years,techs,vintage,commodity);
parameter r2a_spec_cost_fuel(indicator,nodesModel,years,techs,commodity);
parameter r2a_spec_cost_indicator(indicator,indicator_a,accNodesModel,accYears);
parameter r2a_converter_efficiencies(techs,vintage,activity,commodity,commodity_a);
parameter r2a_converter_avail_factor(nodesModel,years,techs,vintage);
parameter r2a_converter_avail_profile(timeModel,nodesModel,years,techs,vintage);

$endif.postcalc
$offVerbatim