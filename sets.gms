
* ==== base dimensions ====
set dummy_year_ordering          / 1970*2100 /;

* nodesData is aggregated to nodesModel via BATINCLUDE
set nodesData                    / DE, FR, IT, AT, CH, DK /;
set nodesModel                   / DE, FR, IT, AT, CH, DK /;
set nodesModelToCalc(nodesModel) / DE, FR, IT, AT, CH, DK /;
set nodesModelSel(nodesModel)

alias (nodesModel,nodesModel_a)

* timeData is aggregated to timeModel via BATINCLUDE
set timeData                     / t0001*t8760 /;
set timeModel                    / t0001*t8760 /;
set timeModelToCalc(timeModel)   / t0001*t0584 /;
set timeModelSel(timeModel)

* Year dimension for technology vintage classes
set vintage                      / 1980, 1990, 2000, 2010, 2020, 2030, 2040, 2050 /;
alias (vintage,vintage_a);

* Year dimension for the optimization
set years                        / 1980, 1990, 2000, 2010, 2020, 2030, 2040, 2050, 2060, 2070 /;
set yearsToCalc(years)           /                         2020, 2030,       2050             /;
set yearsSel(years)


* ==== commodities ====

set commodity_fuels              / Oil, Coal /;
set commodity_synfuels           / H2O, H2, CH4, CO2 /;
set commodity_demands            / Power, Heat /;
set commodity_stored             / LiIon_stor, HydroRes_stor, H2_stor, CH4_stor /;

* merge the set contents together
set commodity /
   #commodity_fuels
   #commodity_synfuels
   #commodity_demands
   #commodity_stored
 /;


* ==== indicators ====

set indicator_accounting         / Invest, OMFix, OMVar, Decom, SystemCost /
set indicator_security           / FirmCap, OpRes, StorRes /;
set indicator_environment        / LandUse, GHG /;

* merge the set contents together
set indicator /
   #indicator_accounting
   #indicator_security
   #indicator_environment
 /;

alias (indicator,indicator_a)


* ==== technologies ====

set convBase_techs               / GT, CCGT, GT_CCS, CCGT_CCS, ST_Coal, ST_Coal_CCS, CHP /;
set synFuel_techs                / Electrolyzer, Methanation /;
set elec_stor_techs              / LiIon, HydroRes /;
set fuel_stor_techs              / H2Tank, CH4Tank /;
set elec_trans_techs             / HVDCGrid /;
set fuel_trans_techs             / CH4Grid /;

set converter_techs /
  #convBase_techs
  #synFuel_techs
  #elec_stor_techs
  #fuel_stor_techs
/;

set storage_techs /
  #elec_stor_techs
  #fuel_stor_techs
/;

set transport_techs /
 #elec_trans_techs 
 #fuel_trans_techs
/;


* ==== activities ====

set activity / act1, act2 /
