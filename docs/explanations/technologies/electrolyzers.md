---
title: "Electrolyzers"
lang: en-US
---

# Electrolysis technologies

## General

Electrolysis describes the process of separating water into it's chemical components hydrogen and oxygen. This can be done by different technological systems such as alkaline electrolysis (AEL) using an electrolytic fluid (usually Potassium-hydroxide - KOH), polymer exchange membrane (PEM) with solid ion transfer media or solid oxide electrolysis cells (SOEC) operating at high temperatures. This last technology can be operated exothermally with high electricity demand and endothermally with lower electricity demand. Hydrogen can then be stored in its chemical form, injected into the gas grid or further synthesized.

## Modeling in REMix

Electrolyzers in REMix are implemented as converters ([core_converter module](../modules/core_converter.html)) between the commodities electricity and hydrogen. An efficiency has to be given as well as techno-economic properties such as specific investments, fix and variable operating costs. 

Other than that, in the core_accounting module, the costs of the electrolyzers (fuel, OMfix, OMvar, annuity).

The core_balance module balances the commodities involved in each time step.

Advanced features, such as the discrete expansion of electrolyzer unit size and unit commitment can be added to the electrolyzer as well. For further informations see [MIP features](../methods/advanced_method_MIP.html).


## Data

In this part, the data that is required for modeling electrolyzers is listed and explained. 

### Source/Sink

In order for the electrolyzer to run, the input and output commodities need to be available. 

**set_commodities.dat**
Example: Electricity, Hydrogen, Heat or respective aliases such as Elec and H2

### Converter

The converter represents the electrolyzer, e.g. an AEL unit with all its ancillary equipment. It is modeled as a black-box converting electricity (and potentially heat) to hydrogen (and potentially heat).

**set_converter_techs.dat**
Example: Electrolyzer_AEL


**set_activities.dat**
Example: HydroGen (mode in which a converter produces hydrogen)

**converter_coefficient.dat**

| converter_coefficient_parameter | Example |
| ------ | ------ |
| coefficient | Set the coefficient for electricity in the "HydroGen" mode to -2.5 and the coeffient of hydrogen to 1 to indicate an efficiency of 40%. |

**converter_capacityParam.dat**

| converter_capacity_parameter | Example |
| ------ | ------ |
| optimize | Set to either 0 if no expansion in the respective node and year for the electrolysis technology should be carried out or 1 if expansion should be calculated. |
| unitsBuild |  |
| unitsLowerLimit | Set to 2 to indicate that two electrolyzer units are already existing. |
| unitsUpperLimit | Set to 5 to indicate that a maximum of five electrolyzer units can be available in this region. This means that three units can be optimized. |

**converter_techParam.dat**

| converter_tech_parameter | Example |
| ------ | ------ |
| activityUpperLimit | Set to 0.9 to indicate an availability factor of 90% for the electrolyzer. |
| lifeTime | Set to 40 to indicate a technical life time of 40 years. |

### Accounting

In the accounting module the costs of the electrolyzer are calculated. 

**set_indicators.dat**
Examples: Invest, OMFix, OMVar

**accounting_sourcesinkFlow.dat**

<> NEEDED for electrolysis?
<>| accounting_sourcesinkFlow_parameter | Example |
<>| ------ | ------ |
<>| perFlow | Set to 0.36 for the indicators "CO2" and "FuelImport" to indicate CO2 emissions of 0.36 kt_CO2/GWh for importing coal. Set to 0.01 for the indicators <>"FuelCost" and "FuelImport" to indicate coal import costs of 0.01M€/GWh. |

**accounting_converterActivity.dat**

| accounting_converterActivity_parameter | Example |
| ------ | ------ |
| perActivity | Set OMVar per activity for the electrolyzer plant to 0.001 to indicate the cost of using the power plant, i.e. 0.001 M€/GWh. |

**accounting_converterUnits.dat**

| accounting_converterUnits_parameter | Example |
| ------ | ------ |
| perUnitBuild | Set to 1500 for "Invest" indicator to specify investment costs 1500M€/GW. |
| useAnnuity | Set to one for "Invest" indicator to indicate that the cost should be calculated as annuities instead of absolute cost. |
| amorTime | Set to 40 for "Invest" indicator to use an amortization time of 40 years. |
| interest | Set to 0.05 for "Invest" indicator to indicate an interest rate of 5% for the calculation of the annuity factor. |
| perUnitTotal | Set to 60 for "OMFix" indicator to indicate OMFix costs of 60M€/GW. |

**accounting_perIndicator.dat**

| accounting_perIndicator_parameter | Example |
| ------ | ------ |
| perIndicator | Set CarbonCost for CO2 emission to 0.06 to indicate a cost of 0.06 M€/kt_CO2. Futhermore, you can link the different cost components, such as CO2 costs, fuel costs, OMVar, and OMFix, to the total system costs by setting a value of 1 for each. |

