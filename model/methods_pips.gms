
* ==== global options ====

$if  not set TIMEBLOCKS           $set TIMEBLOCKS       30
$if  not set CHECKANNO            $set CHECKANNO         1
$if  not set SPLITGDX             $set SPLITGDX          0
$if  not set GDXNAME              $set GDXNAME           miso         
$if  not set KEEPVENAMES          $set KEEPVENAMES       1
$if  not set KEEPUELS             $set KEEPUELS          1
$if  not set BLOCKDIR             $set BLOCKDIR          __blocks

$setglobal GDXSUFFIX
$ife %KEEPVENAMES%==1 $setglobal GDXSUFFIX %GDXSUFFIX%_jacobian
$ife %KEEPVENAMES%==0 $setglobal GDXSUFFIX %GDXSUFFIX%_noVEnames
$ife %KEEPUELS%==0    $setglobal GDXSUFFIX %GDXSUFFIX%_noUELs


* ==== block mappings ====

$eval numberYearBlocksEval card(years)
$eval yearsBlockSize ceil(card(years)/%numberYearBlocksEval%)
set yearsHelper / yH1*yH%yearsBlockSize% /;
set yearsBlocks / yB1*yB%numberYearBlocksEval% /;
set yearsBlockMappingHelper(yearsBlocks, yearsHelper, years) / ( #yearsBlocks . #yearsHelper ) : #years /;
set yearsBlockMapping(yearsBlocks, years);
option yearsBlockMapping<yearsBlockMappingHelper;

$eval numberTimeBlocksEval ceil(%timeBlocks%)
$eval timeModelBlockSize card(timeModel)/%timeBlocks%
set timeModelBlocks / tmB1*tmB%numberTimeBlocksEval% /;
set timeBlockMapping(timeModelBlocks, timeModel);
timeBlockMapping(timeModelBlocks, timeModel)$(ORD(timeModelBlocks) 
    = CEIL(ORD(timeModel) * %timeBlocks% / CARD(timeModel))) = yes;

$eval lastBlock %numberTimeBlocksEval%*%numberYearBlocksEval%
set blocks / bl1*bl%lastBlock% /;
set blocksToCalc(blocks) / bl1*bl%lastBlock% /;
set blockSelected(blocks);

set blockMapping(blocks,yearsBlocks,timeModelBlocks) / #blocks : ( #yearsBlocks . #timeModelBlocks ) /;
set blockAssignmentsHelper(blocks,yearsBlocks,timeModelBlocks,years,timeModel);
blockAssignmentsHelper(blocks,yearsBlocks,timeModelBlocks,years,timeModel)
    $( blockMapping(blocks,yearsBlocks,timeModelBlocks) 
        and yearsBlockMapping(yearsBlocks, years) 
        and timeBlockMapping(timeModelBlocks, timeModel) ) 
    = yes;

set blockAssignments(blocks,years,timeModel);
option blockAssignments < blockAssignmentsHelper;

blockAssignments(blocks,years,timeModel)
    $(NOT yearsToCalc(years) OR NOT timeModelToCalc(timeModel)) 
    = no;
option blocksToCalc < blockAssignments;

set blockAssignments_time(blocks,timeModel);
option blockAssignments_time < blockAssignments;

set blockAssignments_years(blocks,years);
option blockAssignments_years < blockAssignments;

$offorder
scalar annot_blockLast;
annot_blockLast = card(blocksToCalc) + 2;

parameter annot_blockStage(timeModel,years);
parameter annot_blockStage_x(years,timeModel);
annot_blockStage_x(yearsToCalc,timeModelToCalc) 
    = sum(blockAssignments(blocksToCalc,yearsToCalc,timeModelToCalc), ord(blocksToCalc)) + 1;
option annot_blockStage < annot_blockStage_x;
$onorder


* ==== annotation helpers ====

set accouting_indicatorsFromTime(indicator);
accouting_indicatorsFromTime(indicator)
    $( sum ((converter_techs,vintage,activity) 
                $accounting_converterActivity(indicator,converter_techs,vintage,activity,"perActivity"), 1 ) > 0
      OR sum ((yearsToCalc,sourcesink_techs,commodity) 
                $accounting_sourcesinkFlow(indicator,yearsToCalc,sourcesink_techs,commodity,"perFlow"), 1 ) > 0
    ) = yes;

set timeModelLinked_helper(blocks,timeModel);
set timeModelLinked(timeModel);
timeModelLinked_helper(blocks,timeModelToCalc)
    $(blockAssignments_time(blocks,timeModelToCalc) XOR blockAssignments_time(blocks,timeModelToCalc--1)) = yes;
option timeModelLinked<timeModelLinked_helper;


* ==== annotation ====

converter_activity.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity)
        $converter_usedTechAct(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_activityUpperLimit.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_activityLowerLimit.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);


sourcesink_flow.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)    
        $sourcesink_enabled(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_sourcesink_useFixedProfile.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
        $sourcesink_enabled(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_sourcesink_useLowerProfile.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
        $sourcesink_enabled(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_sourcesink_useUpperProfile.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)        
        $sourcesink_enabled(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_sourcesink_useFixedSum.stage(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
        $sourcesink_enabled(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockLast;
Eq_sourcesink_useLowerSum.stage(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
        $sourcesink_enabled(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockLast;
Eq_sourcesink_useUpperSum.stage(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)        
        $sourcesink_enabled(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockLast;


storage_level.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
        $storage_usedTechCom(nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_storage_levelLowerLimit.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
        $storage_usedTechCom(nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc); 
Eq_storage_levelUpperLimit.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
        $storage_usedTechCom(nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc); 


transport_flowAlong.stage(timeModelToCalc,linksModelToCalc,yearsToCalc,transport_techs,vintage)
    $transport_usedTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
transport_flowAgainst.stage(timeModelToCalc,linksModelToCalc,yearsToCalc,transport_techs,vintage)
    $transport_usedTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
    
Eq_transport_flowAlongUpperLimit.stage(timeModelToCalc,linksModelToCalc,yearsToCalc,transport_techs,vintage)
    $transport_usedTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_transport_flowAgainstUpperLimit.stage(timeModelToCalc,linksModelToCalc,yearsToCalc,transport_techs,vintage)
    $transport_usedTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
    = annot_blockStage(timeModelToCalc,yearsToCalc);


$iftheni.opfmethod %opfmethod%==kirchhoff
Eq_transport_dcopf_cycleFlows.stage(timeModelToCalc,yearsToCalc,cycles,gridSegments)
   $sum((linksModelToCalc,transport_techs), gridSegments_dcopf(linksModelToCalc,transport_techs,gridSegments))
    = annot_blockStage(timeModelToCalc,yearsToCalc);

$elseifi.opfmethod %opfmethod%==angle
transport_dcopf_voltageAngle.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,gridSegments)
    $sum(linksModelToCalc, transport_incidenceSegments(nodesModelToCalc,linksModelToCalc,yearsToCalc,gridSegments))
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_transport_dcopf_angleFlows.stage(timeModelToCalc,linksModelToCalc,yearsToCalc,gridSegments)
    $sum(transport_techs, gridSegments_dcopf(linksModelToCalc,transport_techs,gridSegments))
    = annot_blockStage(timeModelToCalc,yearsToCalc);
$endif.opfmethod


Eq_balance_commodites.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_balance_commodites.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,commodity)
    $( balance_usedStorage(nodesModelToCalc,yearsToCalc,commodity)
        AND timeModelLinked(timeModelToCalc) )        
    = annot_blockLast;


Eq_accounting_indicatorCalc.stage(accNodesModel,accYears,indicator)
        $( activeIndicators(accNodesModel,accYears,indicator)
            AND accouting_indicatorsFromTime(indicator) )
    = annot_blockLast;


* ==== write jacobian ====
yearsSel(years)$yearsToCalc(years) = yes;
timeModelSel(timeModel)$timeModelToCalc(timeModel) = yes;
nodesModelSel(nodesModel)$nodesModelToCalc(nodesModel) = yes;

if (sum(nodesModelSel, 1)>40 or sum(timeModelSel, 1)>50,
   option limrow=0, limcol=0, solprint=off;
else
   option limrow=100000, limcol=100000, solprint=on;
);

$setenv GDXCOMPRESS 1

option MIP = ConvertD;
miso.optfile = 1;

file opt / "%gams.optdir%/convertd.opt" /;
put opt;
put "jacobian %BLOCKDIR%/%GDXNAME%%GDXSUFFIX%.gdx" /;
putclose;

if (opti_sense<0,
solve miso minimizing accounting_objective using MIP;
else
solve miso maximizing accounting_objective using MIP;
);


* ==== write check and split jacobian ====

$ifthene.checkanno %CHECKANNO%==1 
scalar maxStages; maxStages = sum(blocksToCalc, 1) + 2;
$offlisting
$include %modeldir%/methods_checkanno.gms
$onlisting
put_utility 'shell' / 'gams %gams.scrDir%checkanno.gms profile=%gams.profile% --jacFileName=%GDXNAME%%GDXSUFFIX%.gdx lo=4 --maxStages=' maxStages:0:0 ' --skipFix=1';
$endif.checkanno

$ifthene.splitgdx %SPLITGDX%==1 
scalar nbBlocks; nbBlocks = sum(blocksToCalc, 1) + 1;
execute "mkdir -p %BLOCKDIR%"
execute "mv %GDXNAME%%GDXSUFFIX%.gdx %BLOCKDIR%/."
put_utility 'shell' / ' gmschk -T -X -g %gams.sysdir% ' nbBlocks:0:0 ' %BLOCKDIR%/%GDXNAME%%GDXSUFFIX%.gdx';
put_utility 'shell' / ' find %BLOCKDIR% -regex .*[0-9]+.gdx -exec gdxcopy -v7c -Replace {} \;';
execute "rm %BLOCKDIR%/%GDXNAME%%GDXSUFFIX%.gdx"
execute "rm %BLOCKDIR%/%GDXNAME%%GDXSUFFIX%.map"
$endif.splitgdx
