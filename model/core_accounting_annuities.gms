// SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
// SPDX-License-Identifier: BSD-3-Clause


* Calculation of annuities

abort$(sum((indicator,nodesModelToCalc,converter_techs,vintage)
        $(accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"useAnnuity") = 1
        and accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"amorTime") < 1), 1) > 0 )
    "Core_Accounting: Some converter technologies use annuities but have no amortization time"

parameter accounting_annuityFactor_converter(indicator,nodesModel,converter_techs,vintage);
accounting_annuityFactor_converter(indicator,nodesModelToCalc,converter_techs,vintage)
    $accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"useAnnuity")
    = 
    accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"interest")
        * (1 + accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"interest"))
        ** accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"amorTime")
    / ((1 + accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"interest"))
        ** accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"amorTime") - 1);


abort$(sum((indicator,nodesModelToCalc,storage_techs,vintage)
        $(accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"useAnnuity") = 1
        and accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"amorTime") < 1), 1) > 0 )
    "Core_Accounting: Some storage technologies use annuities but have no amortization time"

parameter accounting_annuityFactor_storage(indicator,nodesModel,storage_techs,vintage);
accounting_annuityFactor_storage(indicator,nodesModelToCalc,storage_techs,vintage)
    $accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"useAnnuity")
    = 
    accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"interest")
        * (1 + accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"interest"))
        ** accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"amorTime")
    / ((1 + accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"interest"))
        ** accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"amorTime") - 1);


abort$(sum((indicator,linksModelToCalc,transport_techs,vintage)
        $(accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"useAnnuity") = 1
        and accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"amorTime") < 1), 1) > 0 )
    "Core_Accounting: Some transport line technologies use annuities but have no amortization time"

parameter accounting_annuityFactor_transportLines(indicator,linksModel,transport_techs,vintage);
accounting_annuityFactor_transportLines(indicator,linksModelToCalc,transport_techs,vintage)
    $accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"useAnnuity")
    = 
    accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"interest")
        * (1 + accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"interest"))
        ** accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"amorTime")
    / ((1 + accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"interest"))
        ** accounting_transportLines(indicator,linksModelToCalc,transport_techs,vintage,"amorTime") - 1);



abort$(sum((indicator,linksModelToCalc,transport_techs,vintage,distanceType)
        $(accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"useAnnuity") = 1
        and accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"amorTime") < 1), 1) > 0 )
    "Core_Accounting: Some transport distance technologies use annuities but have no amortization time"

parameter accounting_annuityFactor_transportDistance(indicator,linksModel,transport_techs,vintage,distanceType);
accounting_annuityFactor_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType) = 1;
    
accounting_annuityFactor_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType)
    $accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"useAnnuity")
    = 
    accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"interest")
        * (1 + accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"interest"))
        ** accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"amorTime")
    / ((1 + accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"interest"))
        ** accounting_transportDistance(indicator,linksModelToCalc,transport_techs,vintage,distanceType,"amorTime") - 1);
