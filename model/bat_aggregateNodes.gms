$setargs paramOut paramIn operator weightingFactor

$if "%operator%"==""        $setlocal operator           sum
$if "%weightingFactor%"=="" $setlocal weightingFactor    1

%paramOut%$nodesModelToCalc(nodesModel)
    = %operator%(nodesData$aggregateNodesModel(nodesData,nodesModel), %paramIn% * %weightingFactor%) ;
