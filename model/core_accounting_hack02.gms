compoundIndicatorsFullExt(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a,accNodesModel_aa,accYears_aa,indicator_aa)
    $(compoundIndicatorsFull_act(accNodesModel,accYears,indicator)
        and compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        and not accounting_indicatorBounds(accNodesModel_a,accYears_a,indicator_a,"isVariable")
        and map_accRegions(accNodesModel_aa,accNodesModel_a)
        and map_accYears(accYears_aa,accYears_a))
    = compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a)
        * accounting_perIndicator(indicator_a,indicator_aa,accNodesModel_aa,accYears_aa,"perIndicator");

compoundIndicatorsFull(accNodesModel,accYears,indicator,accNodesModel_aa,accYears_aa,indicator_aa)
    $(compoundIndicatorsFull_act(accNodesModel,accYears,indicator)
      and sum((accNodesModel_a,accYears_a,indicator_a)
              $compoundIndicatorsFullExt(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a,accNodesModel_aa,accYears_aa,indicator_aa), 1))
    = sum((accNodesModel_a,accYears_a,indicator_a)
              $(compoundIndicatorsFullExt(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a,accNodesModel_aa,accYears_aa,indicator_aa)),
          compoundIndicatorsFullExt(accNodesModel,accYears,indicator,accNodesModel_a,accYears_a,indicator_a,accNodesModel_aa,accYears_aa,indicator_aa));

option compoundIndicatorsFull_act < compoundIndicatorsFull;
