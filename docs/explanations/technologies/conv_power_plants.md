---
title: "Conventional power plants"
lang: en-US
---

# Conventional power plants

## General

Conventional power plants convert a (fossil) fuel into electricity (and CO$_2$). An example is a coal power plant. In this power plant coal is burned to generate electricity. At the same time, the power plant emits CO$_2$.

## Modeling in REMix

The core_sourcesink module can provide the fuel needed to run the power plant and the electricity demand that needs to be met.

The essential part to model conventionl power plants is the [core_converter module](https://miso.pages.gitlab.dlr.de/docs/explanations/modules/core_converter.html).
In this module commodities can be converted into other commodities.
Advanced features, such as the discrete expansion of power plants and unit commitment can be added to the conventional power plants as well. For further informations see [MIP features](https://miso.pages.gitlab.dlr.de/docs/explanations/methods/advanced_method_MIP.html).

Other than that, in the core_accounting module, the costs of the power plants (fuel, OMfix, OMvar, annuity) and the emission of CO$_2$ are accounted for.

The core_balance module balances the commities involved.

## Data

In this part, the data that is required for modeling conventional power plants is listed and explained for the use-case of a coal power plant. Further optional features can be found in [modules](https://miso.pages.gitlab.dlr.de/docs/explanations/modules.html).

### Source/Sink

In order to be able run the power plant, the fuel needs to be available. In our case, the coal can be imported from outside the modeling scope by implementing a fuel source.

**set_commodities.dat**
In this file all commodities are listed that can be used and converted by the converter technologies.
Examples: Electricity, Coal, ...

**set_sourcesink_techs.dat**
In this file sources and sinks for commities are listed.
Examples: FuelImport, Demand, ...

**sourcesink_config.dat**

Set dependency: nodesModel, years, sourcesink_techs, commodity, sourcesink_config_parameter

| sourcesink_config_parameter | Explanation |
| ------ | ------ |
| usesFixedProfile | A fixed time series for flows from the source or to the sink shall be used. Can be used to include a fixed profile for the electricity demand. The profile can be specified in sourcesink_timeSeries.dat. |
| usesLowerProfile | A lower bound time series for flows from the source or to the sink shall be used. This can be used to make sure that a fuel can not be sold outside of the modeling scope if no time series is further specified, since the default value for the profile will then be zero. |
| usesUpperSum |  An upper bound annual sum for flows from the source or to the sink shall be used. This can be used to indicate the annual amount of fuel that is availabe. The amount can be specified in sourcesink_annualSum.dat. |

**sourcesink_timeSeries.dat**

Set dependency: nodesData, years, sourcesink_techs, commodity, sourcesink_timeSeries_parameter, timeModel

| sourcesink_timeSeries_parameter | Explanation |
| ------ | ------ |
| fixed | Fixed profile for flows from the source or to the sink. Can be used to indicate a fixed profile for the electricity demand. |

**sourcesink_annualSum.dat**

Set dependency: nodesData, years, sourcesink_techs, commodity, sourcesink_annualSum_parameter

| sourcesink_annualSum_parameter | Explanation |
| ------ | ------ |
| upper | Upper bound for the annual sum for flows from the source or to the sink. Can be used to indicate the annual amount of fuel that is available. |

### Converter

The converter represents the conventional power plant, so in our case a coal power plant. It converts the imported coal to electricity.

**set_converter_techs.dat**
The power plant technologies are listed here.
Example: Coal_PP

**set_activities.dat**
All modes with which the converter technologies can be operated need to be added here.
Example: Powergen (mode in which a converter produces electricity)

**converter_coefficient.dat**

Set dependency: converter_techs, vintage, activity, commodity, converter_coefficient_parameter

| converter_coefficient_parameter | Explanation |
| ------ | ------ |
| coefficient | This coefficient indicates the used or provided commodities per unit and therefore corresponds to the efficiency of the power plant. Negative values indicate inputs, positive values indicate outputs. |

**converter_capacityParam.dat**

Set dependency: nodesData, years, converter_techs, converter_capacity_parameter

| converter_capacity_parameter | Explanation |
| ------ | ------ |
| unitsLowerLimit | Lower limit on total units. This parameter indicates the minimum number of units that need to be expanded by the optimizer. This can be used to indicate the units that are already existing. |
| unitsUpperLimit | Upper limit on total number of units of all vintage classes. The difference between the unitsUpperLimit and the unitsLowerLimit indicates the number of units that can be optimized. |

**converter_techParam.dat**

Set dependency: converter_techs, vintage, converter_tech_parameter

| converter_tech_parameter | Explanation |
| ------ | ------ |
| lifeTime | Technical life time of the unit for calculating decommissioning. A life time of zero means that the technology is not available. |

### Accounting

In the accounting module the costs of the power plant are calculated. In our case, we can also account for the carbon emission as indicator here. (Another option would be to include carbon as commodity to be able to use and/or store the emitted CO$_2$.)

**set_indicators.dat**
In this file all indicators are listed that are needed for accounting.
Examples: CO2, CarbonCost, FuelCost, Invest, OMFix, OMVar, SystemCost...

**accounting_sourcesinkFlow.dat**

Set dependency: indicator, accNodesData, years, sourcesink_techs, commodity, accounting_sourcesinkFlow_parameter

| accounting_sourcesinkFlow_parameter | Explanation |
| ------ | ------ |
| perFlow | Indicator coefficient per commodity flow across system boundaries. You can specify here how much CO$_2$ is emitted per fuel unit that is imported. Furthermore, you can specify the cost of importing fuels here. |

**accounting_converterActivity.dat**

Set dependency: indicator, accNodesData, converter_techs, vintage, activity, accounting_converterActivity_parameter

| accounting_converterActivity_parameter | Explanation |
| ------ | ------ |
| perActivity | Indicator coefficient per unit activity. You can indicate the OMVar here, i.e. the cost of using the power plant. |

**accounting_converterUnits.dat**

Set dependency: indicator, accNodesData, converter_techs, vintage, accounting_converterUnits_parameter

| accounting_converterUnits_parameter | Explanation |
| ------ | ------ |
| perUnitBuild | Indicator coefficient per built unit. You can specify the investment costs here. |
| useAnnuity | Here, you can specify if the cost should be calculated as annuities instead of absolute cost. |
| amorTime | (Only required for annuity) The time used for the calculation of the annuity factors. |
| interest | (Only required for annuity) The interest rate used for the calculation of the annuity factors. |
| perUnitTotal | Indicator coefficient per active unit. You can specify the OMFix costs here. |

**accounting_perIndicator.dat**

Set dependency: indicator,indicator,accNodesData,accYears, accounting_perIndicator_parameter

| accounting_perIndicator_parameter | Explanation |
| ------ | ------ |
| perIndicator | Indicator coefficient per indicator used for endpoint indicators. You can specify here the costs for emitting CO$_2$. Futhermore, you can link the different cost components, such as CO$_2$ costs, fuel costs, OMVar, and OMFix, to the total system costs. |

