
* ==== base dimensions ====
set dummy_year_ordering / 1970*2100 /;

* nodesData is aggregated to nodesModel via BATINCLUDE
set nodesData           / DE, FR, IT, AT, CH, DK /;
set nodesModel          / DE, FR, IT, AT, CH, DK /;
set nodesModelSel(nodesModel)

* timeData is aggregated to timeModel via BATINCLUDE
set timeData            / t1*t8760 /;
set timeModel           / t1*t8760 /;
set timeModelSel(timeModel)

* Year dimension for technology vintage classes
set vintage             / 1980, 1990, 2000, 2010, 2020, 2030, 2040, 2050 /;
alias (vintage, vintage_a);

* Year dimension for the optimization
set years               / 1980, 1990, 2000, 2010, 2020, 2030, 2040, 2050, 2060, 2070 /;
set yearsToCalc(years)  /                         2020, 2030, 2040, 2050             /;
set yearsSel(years)


* ==== commodities ====

set commodity_fuels      / NGas, Coal /;
set commodity_synfuels   / H2O, H2, CH4, CO2 /;
set commodity_accounting / Cost, FirmCap, OpRes /;
set commodity_demands    / Power, Heat /;

* merge the set contents together
set commodity /
   #commodity_fuels
   #commodity_synfuels
   #commodity_accounting
   #commodity_demands
 /;


* ==== technologies ====

set convBase_techs      / GT, CCGT, GT_CCS, CCGT_CCS, ST_Coal, ST_Coal_CCS, CHP /;
set synFuel_techs       / Electrolyzer, Methanation /;
set elec_stor_techs     / LiIon, PbAc, VRF /;
set fuel_stor_techs     / H2_cavern, CH4_cavern  /;

set converter_techs /
  #convBase_techs
  #synFuel_techs
/;

set storage_techs /
  #elec_stor_techs
  #fuel_stor_techs
/;


* ==== activities ====

set activity / act1, act2 /
