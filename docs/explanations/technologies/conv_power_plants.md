---
title: "Thermal power plants"
lang: en-US
---

# Thermal power plants

## General

Thermal power plants convert a (fossil) fuel into electricity (and CO2). An example is a coal power plant. In this power plant coal is burned to generate electricity. At the same time, the power plant emits CO2.

## Modeling in REMix

```{figure} ../../img/Coal_PP.png
:align: center
Figure: Schema of thermal power plant implementation in REMix.
```

The [core_sourcesink](../../reference/remix.model/core_sourcesink.html) module can provide the fuel needed to run the power plant and the electricity demand that needs to be met.

The essential part to model conventionl power plants is the [core_converter module](../../reference/remix.model/core_converter.html).
In this module commodities can be converted into other commodities.
Advanced features, such as the discrete expansion of power plants and unit commitment can be added to the thermal power plants as well. For further informations see [MIP features](../explanations/methods/advanced_method_MIP.html).

Other than that, in the core_accounting module, the costs of the power plants (fuel, OMfix, OMvar, annuity) and the emission of CO2 are accounted for.

The core_balance module balances the commodities involved in each time step.

## Data

In this part, the data that is required for modeling thermal power plants is listed and explained for the use-case of a coal power plant. Further optional features can be found in the [remix model reference](../../reference/remix.model/index.html).

### Source/Sink

In order to be able run the power plant, the fuel needs to be available. In our case, the coal can be imported from outside the modeling scope by implementing a fuel source.

**set_commodities.dat**
Example: Electricity, Coal

**set_sourcesink_techs.dat**
Example: FuelImport

**sourcesink_config.dat**

| sourcesink_config_parameter | Example |
| ------ | ------ |
| usesLowerProfile | Set to 1 to make sure that a fuel can not be sold outside of the modeling scope, since the default value for the profile will then be zero (if no profile is further specified). |
| usesUpperSum |  Set to 1 to indicate the annual amount of fuel that is availabe. The amount can be specified in sourcesink_annualSum.dat. |

**sourcesink_annualSum.dat**

| sourcesink_annualSum_parameter | Example |
| ------ | ------ |
| upper | Set to inf to indicate that an unlimited annual amount of coal is available. |

### Converter

The converter represents the thermal power plant, so in our case a coal power plant. It converts the imported coal to electricity.

**set_converter_techs.dat**
Example: Coal_PP

**set_activities.dat**
Example: Powergen (mode in which a converter produces electricity)

**converter_coefficient.dat**

| converter_coefficient_parameter | Example |
| ------ | ------ |
| coefficient | Set the coefficient for the coal in the "Powergen" mode to -2.5 and the coefficient of electricity to one to indicate an efficiency of 40%. |

**converter_capacityParam.dat**

| converter_capacity_parameter | Example |
| ------ | ------ |
| unitsLowerLimit | Set to 2 to indicate that two coal power plant units are already existing. |
| unitsUpperLimit | Set to 5 to indicate that a maximum of five coal power plants can be available in this region. This means that three units can be optimized. |

**converter_techParam.dat**

| converter_tech_parameter | Example |
| ------ | ------ |
| activityUpperLimit | Set to 0.9 to indicate an availability factor of 90% for the coal power plant. |
| lifeTime | Set to 40 to indicate a technical life time of 40 years. |

### Accounting

In the accounting module the costs of the power plant are calculated. In our case, we can also account for the carbon emission as indicator here. (Another option would be to include carbon as commodity to be able to use and/or store the emitted CO2.)

**set_indicators.dat**
Examples: CO2, CarbonCost, FuelCost, Invest, OMFix, OMVar

**accounting_sourcesinkFlow.dat**

| accounting_sourcesinkFlow_parameter | Example |
| ------ | ------ |
| perFlow | Set to 0.36 for the indicators "CO2" and "FuelImport" to indicate CO2 emissions of 0.36 kt_CO2/GWh for importing coal. Set to 0.01 for the indicators "FuelCost" and "FuelImport" to indicate coal import costs of 0.01M€/GWh. |

**accounting_converterActivity.dat**

| accounting_converterActivity_parameter | Example |
| ------ | ------ |
| perActivity | Set OMVar per activity for the coal power plant to 0.001 to indicate the cost of using the power plant, i.e. 0.001M€/GWh. |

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

