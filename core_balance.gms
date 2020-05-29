
* ==== declaration of equations ====

Equations
  Eq_balance_commodites(timeModel,nodesModel,years,commodity
    ) "Balance for each commodity used in each timestep, region, and year";


* ==== definition of equations ====
    
Eq_balance_commodites(timeModelSel,nodesModelSel,yearsSel,commodity)
    ..
    sum((converter_techs,vintage,activity)
            $(converter_activityParam(converter_techs,vintage,activity,commodity,"coefficient") <> 0
                AND converter_usedTech(nodesModelSel,yearsSel,converter_techs,vintage)),
        converter_activity(timeModelSel,nodesModelSel,yearsSel,converter_techs,vintage,activity)
        * converter_activityParam(converter_techs,vintage,activity,commodity,"coefficient") )
        
    + sourcesink_flow(timeModelSel,nodesModelSel,yearsSel,commodity)
        $sourcesink_enabled(nodesModelSel,yearsSel,commodity)
    =e=
    0;


* ==== model definition ====

Model M_core_balance
/
  Eq_balance_commodites
/;
