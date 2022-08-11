---
title: Accounting input
lang: en-UK
---
 # accounting_input
 ## Input Files
 ### accounting_converterUnits
 Comprises coefficients to account for indicators of converter units.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| perUnitBuild | Indicator per new unit | Indicator coefficient per new unit |  |
| perUnitDecom | Indicator per decommissioned unit | Indicator coefficient per decommissioned unit |  |
| perUnitTotal | Indicator per existing unit | Indicator coefficient per existing unit |  |
| useAnnuity | Use Annuity | Specify if the cost should be calculated as annuities instead of absolute cost | enum:[0,1] |
| amorTime | Amortization Time | (Only required for annuity) The time used for the calculation of the annuity factors | minimum:0;needs:[useAnnuity] |
| interest | Interest | (Only required for annuity) The interest rate used for the calculation of the annuity factors | needs:[useAnnuity] |
 
 ### accounting_converterActivity
 Comprises coefficients to account for indicators that arise through activities performed by units.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| perActivity | Indicator per Activity | Indicator coefficient per unit activity |  |
 
 ### accounting_converterStartup
 Comprises coefficients to account for costs arising from converter unit startups and/or ramping.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| perStartup | Indicator per Startup | Indicator coefficient per unit startup |  |
| perRamp | Indicator per ramping | Indicator coefficient per unit ramping |  |
| perRampPos | Indicator per positive ramping | Indicator coefficient per unit positive ramping |  |
| perRampNeg | Indicator per negative ramping | Indicator coefficient per unit negative ramping |  |
 
 ### accounting_storageUnits
 Comprises coefficients to account for costs of storage units.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| perUnitBuild | Indicator per new unit | Indicator coefficient per new unit | --- |
| perUnitDecom | Indicator per decommissioned unit | Indicator coefficient per decommissioned unit | --- |
| perUnitTotal | Indicator per existing unit | Indicator coefficient per existing unit | --- |
| useAnnuity | Use Annuity | Specify if the cost should be calculated as annuities instead of absolute cost | enum:[0,1] |
| amorTime | Amortisation Time | (Only required for annuity) The time used for the calculation of the annuity factors | minimum:0;needs:[useAnnuity] |
| interest | Interest | (Only required for annuity) The interest rate used for the calculation of the annuity factors | needs:[useAnnuity] |
 
 ### accounting_transportLines
 Comprises coefficients to account for costs arising from building and using transport lines per line built.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| perLineBuild | Indicator per new line | Indicator coefficient per new line |  |
| perLineDecom | Indicator per decommissioned line | Indicator coefficient per decommissioned line |  |
| perLineTotal | Indicator per existing line | Indicator coefficient per existing line |  |
| perFlow | Indicator per flow on a line | Indicator coefficient per flow on a line independent of direction |  |
| perFlowAlong | Indicator per flow along the line | Indicator coefficient per flow along the direction of the line |  |
| perFlowAgainst | Indicator per flow against the line | Indicator coefficient per flow against the direction of the line |  |
| useAnnuity | Use Annuity | Specify if the cost should be calculated as annuities instead of absolute cost | enum:[0,1] |
| amorTime | Amortisation Time | (Only required for annuity) The time used for the calculation of the annuity factors | minimum:0;needs:[useAnnuity] |
| interest | Interest | (Only required for annuity) The interest rate used for the calculation of the annuity factors | needs:[useAnnuity] |
 
 ### accounting_transportDistance
 Comprises coefficients to account for costs arising from building and using transport lines relative to the line lengths.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| perDistanceBuild | Indicator per new line and distance | Indicator coefficient per new line times distance |  |
| perDistanceDecom | Indicator per decommissioned line and distance | Indicator coefficient per decommissioned line times distance |  |
| perDistanceTotal | Indicator per existing line and distance | Indicator coefficient per existing line times distance |  |
| perFlow | Indicator per flow and distance on a line | Indicator coefficient per flow times distance on a line independent of direction |  |
| perFlowAlong | Indicator per flow and distance along the line | Indicator coefficient per flow times distance along the direction of the line |  |
| perFlowAgainst | Indicator per flow and distance against the line | Indicator coefficient per flow times distance against the direction of the line |  |
| useAnnuity | Use Annuity | Specify if the cost should be calculated as annuities instead of absolute cost | enum:[0,1] |
| amorTime | Amortization Time | (Only required for annuity) The time used for the calculation of the annuity factors | minimum:0;needs:[useAnnuity] |
| interest | Interest | (Only required for annuity) The interest rate used for the calculation of the annuity factors | needs:[useAnnuity] |
 
 ### accounting_sourcesinkFlow
 Comprises coefficients to account for costs arising from sources and sinks per commodity flow or per peak.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| perFlow | Indicator per commodity flow | Indicator coefficient per commodity flow across system boundaries |  |
| perPeak | Indicator per commodity peak | Indicator coefficient per peak (only applied to rescalable profiles) |  |
 
 ### accounting_perIndicator
 Accounting per indicator describe accounting coefficients per indicator used for endpoint indicators.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| perIndicator | Indicator per indicator | Indicator coefficient per indicator used for endpoint indicators |  |
 
 ### accounting_indicatorBounds
 Accounting indicator bounds describe overall indicator bounds such as the objective value, social discount rate, lower and upper bounds for the indicator etc.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| obj | Indicator Objective | Set the indicator to be the objective value, -1 for minimization, 1 for maximization. | enum:[1,0,-1] |
| isVariable | Indicator as variable | Allows to declare an indicator as a free variable instead of an indirect variable. | enum:[0,1] |
| useFixed | Use Fixed Value | Use a fixed value for the indicator. | enum:[0,1] |
| fixedValue | Fixed Value | Value to be fixed for the indicator. |  |
| useLower | Use Lower Value | Use a lower bound for the indicator. | enum:[0,1] |
| lowerValue | Lower Value | Value of the lower bound for the indicator. |  |
| useUpper | Use Upper | Use an upper bound for the indicator. | enum:[0,1] |
| upperValue | Upper Value | Value of the upper bound for the indicator. |  |
| discount | Discount | The social discount rate for the indicator. |  |
| integral | Integral Indicator | If enabled, the indicator will also be accounted for the years between the year slices. | enum:[0,1] |
| endyear | End Year for Integral | (Only required for integral indicators) The number of years used for the last year slice or perpetuity. |  |
| mga | Modelling to Generate Alternatives (MGA) | Set the indicator to a MGA distance to be maximized. | enum:[0,1] |
| pareto | Pareto front indicator | Set the seconday indicator for the Pareto front indicator, -1 for minimization, 1 for maximization. | enum:[1,0,-1] |
 
 ### accounting_indicatorBounds_links
 Accounting indicator bounds per links describe fixed, upper and lower values for the indicator for each link.
 
| Name | Title | Description | Constraints | 
| ------ | ------ | ------ | ------ | ------ | 
| useFixed | Use fixed value | Use a fixed value for the indicator. | enum:[0,1] |
| fixedValue | Fixed value | Value to be fixed for the indicator. |  |
| useLower | Use lower value | Use a lower bound for the indicator. | enum:[0,1] |
| lowerValue | Lower value | Value of the lower bound for the indicator. |  |
| useUpper | Use upper value | Use an upper bound for the indicator. | enum:[0,1] |
| upperValue | Upper value | Value of the upper bound for the indicator. |  |
 
