* SPDX-FileCopyrightText: Copyright (c) 2023 German Aerospace Center (DLR)
* SPDX-License-Identifier: BSD-3-Clause

* Calculation of annuities

abort$(sum((indicator,nodesModelToCalc,converter_techs,vintage)
        $(accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"useAnnuity") = 1
        and accounting_converterUnits(indicator,nodesModelToCalc,converter_techs,vintage,"amorTime") < 1), 1) > 0 )
    "Accounting: Some converter technologies use annuities but have no amortization time"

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
    "Accounting: Some storage technologies use annuities but have no amortization time"

parameter accounting_annuityFactor_storage(indicator,nodesModel,storage_techs,vintage);
accounting_annuityFactor_storage(indicator,nodesModelToCalc,storage_techs,vintage)
    $accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"useAnnuity")
    = 
    accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"interest")
        * (1 + accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"interest"))
        ** accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"amorTime")
    / ((1 + accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"interest"))
        ** accounting_storageUnits(indicator,nodesModelToCalc,storage_techs,vintage,"amorTime") - 1);


abort$(sum((indicator,linksModelToCalc,transfer_techs,vintage)
        $(accounting_transferLink(indicator,linksModelToCalc,transfer_techs,vintage,"useAnnuity") = 1
        and accounting_transferLink(indicator,linksModelToCalc,transfer_techs,vintage,"amorTime") < 1), 1) > 0 )
    "Accounting: Some transfer technologies use annuities but have no amortization time"

parameter accounting_annuityFactor_transferLink(indicator,linksModel,transfer_techs,vintage);
accounting_annuityFactor_transferLink(indicator,linksModelToCalc,transfer_techs,vintage)
    $accounting_transferLink(indicator,linksModelToCalc,transfer_techs,vintage,"useAnnuity")
    = 
    accounting_transferLink(indicator,linksModelToCalc,transfer_techs,vintage,"interest")
        * (1 + accounting_transferLink(indicator,linksModelToCalc,transfer_techs,vintage,"interest"))
        ** accounting_transferLink(indicator,linksModelToCalc,transfer_techs,vintage,"amorTime")
    / ((1 + accounting_transferLink(indicator,linksModelToCalc,transfer_techs,vintage,"interest"))
        ** accounting_transferLink(indicator,linksModelToCalc,transfer_techs,vintage,"amorTime") - 1);



abort$(sum((indicator,linksModelToCalc,transfer_techs,vintage,link_types)
        $(accounting_transferDistance(indicator,linksModelToCalc,transfer_techs,vintage,link_types,"useAnnuity") = 1
        and accounting_transferDistance(indicator,linksModelToCalc,transfer_techs,vintage,link_types,"amorTime") < 1), 1) > 0 )
    "Accounting: Some transfer-per-distance technologies use annuities but have no amortization time"

parameter accounting_annuityFactor_transferDistance(indicator,linksModel,transfer_techs,vintage,link_types);
accounting_annuityFactor_transferDistance(indicator,linksModelToCalc,transfer_techs,vintage,link_types) = 1;
    
accounting_annuityFactor_transferDistance(indicator,linksModelToCalc,transfer_techs,vintage,link_types)
    $accounting_transferDistance(indicator,linksModelToCalc,transfer_techs,vintage,link_types,"useAnnuity")
    = 
    accounting_transferDistance(indicator,linksModelToCalc,transfer_techs,vintage,link_types,"interest")
        * (1 + accounting_transferDistance(indicator,linksModelToCalc,transfer_techs,vintage,link_types,"interest"))
        ** accounting_transferDistance(indicator,linksModelToCalc,transfer_techs,vintage,link_types,"amorTime")
    / ((1 + accounting_transferDistance(indicator,linksModelToCalc,transfer_techs,vintage,link_types,"interest"))
        ** accounting_transferDistance(indicator,linksModelToCalc,transfer_techs,vintage,link_types,"amorTime") - 1);
