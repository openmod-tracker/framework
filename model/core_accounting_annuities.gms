
* Calculation of annuities

abort$(sum((indicator,converter_techs,vintage)
        $(accounting_converterUnits(indicator,converter_techs,vintage,"useAnnuity") = 1
        AND accounting_converterUnits(indicator,converter_techs,vintage,"amorTime") < 1), 1) > 0 )
    "Core_Accounting: Some converter technologies use annuities but have no amortisation time"

parameter accounting_annuityFactor_converter(indicator,converter_techs,vintage);
accounting_annuityFactor_converter(indicator,converter_techs,vintage) = 1;

accounting_annuityFactor_converter(indicator,converter_techs,vintage)
    $accounting_converterUnits(indicator,converter_techs,vintage,"useAnnuity")
    = 
    round(
      accounting_converterUnits(indicator,converter_techs,vintage,"interest")
        * (1 + accounting_converterUnits(indicator,converter_techs,vintage,"interest"))
        ** accounting_converterUnits(indicator,converter_techs,vintage,"amorTime")
      / ((1 + accounting_converterUnits(indicator,converter_techs,vintage,"interest"))
        ** accounting_converterUnits(indicator,converter_techs,vintage,"amorTime") - 1) , 4);


abort$(sum((indicator,storage_techs,vintage)
        $(accounting_storageUnits(indicator,storage_techs,vintage,"useAnnuity") = 1
        AND accounting_storageUnits(indicator,storage_techs,vintage,"amorTime") < 1), 1) > 0 )
    "Core_Accounting: Some storage technologies use annuities but have no amortisation time"

parameter accounting_annuityFactor_storage(indicator,storage_techs,vintage);
accounting_annuityFactor_storage(indicator,storage_techs,vintage) = 1;

accounting_annuityFactor_storage(indicator,storage_techs,vintage)
    $accounting_storageUnits(indicator,storage_techs,vintage,"useAnnuity")
    = 
    round(
      accounting_storageUnits(indicator,storage_techs,vintage,"interest")
        * (1 + accounting_storageUnits(indicator,storage_techs,vintage,"interest"))
        ** accounting_storageUnits(indicator,storage_techs,vintage,"amorTime")
      / ((1 + accounting_storageUnits(indicator,storage_techs,vintage,"interest"))
        ** accounting_storageUnits(indicator,storage_techs,vintage,"amorTime") - 1) , 4);


abort$(sum((indicator,transport_techs,vintage)
        $(accounting_transportLines(indicator,transport_techs,vintage,"useAnnuity") = 1
        AND accounting_transportLines(indicator,transport_techs,vintage,"amorTime") < 1), 1) > 0 )
    "Core_Accounting: Some transport line technologies use annuities but have no amortisation time"

parameter accounting_annuityFactor_transportLines(indicator,transport_techs,vintage);
accounting_annuityFactor_transportLines(indicator,transport_techs,vintage) = 1;
    
accounting_annuityFactor_transportLines(indicator,transport_techs,vintage)
    $accounting_transportLines(indicator,transport_techs,vintage,"useAnnuity")
    = 
    round(
      accounting_transportLines(indicator,transport_techs,vintage,"interest")
        * (1 + accounting_transportLines(indicator,transport_techs,vintage,"interest"))
        ** accounting_transportLines(indicator,transport_techs,vintage,"amorTime")
      / ((1 + accounting_transportLines(indicator,transport_techs,vintage,"interest"))
        ** accounting_transportLines(indicator,transport_techs,vintage,"amorTime") - 1) , 4);



abort$(sum((indicator,transport_techs,vintage,distanceType)
        $(accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"useAnnuity") = 1
        AND accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"amorTime") < 1), 1) > 0 )
    "Core_Accounting: Some transport distance technologies use annuities but have no amortisation time"

parameter accounting_annuityFactor_transportDistance(indicator,transport_techs,vintage,distanceType);
accounting_annuityFactor_transportDistance(indicator,transport_techs,vintage,distanceType) = 1;
    
accounting_annuityFactor_transportDistance(indicator,transport_techs,vintage,distanceType)
    $accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"useAnnuity")
    = 
    round(
      accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"interest")
        * (1 + accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"interest"))
        ** accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"amorTime")
      / ((1 + accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"interest"))
        ** accounting_transportDistance(indicator,transport_techs,vintage,distanceType,"amorTime") - 1) , 4);
       