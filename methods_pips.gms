
* ==== global options ====

$if  not set USEYEARBLOCKS        $set USEYEARBLOCKS     1
$if  not set NUMBERTIMEBLOCKS     $set NUMBERTIMEBLOCKS  30
$if  not set KEEPVENAMES          $set KEEPVENAMES       1
$if  not set KEEPUELS             $set KEEPUELS          1
$if  not set CHECKANNO            $set CHECKANNO         1
$if  not set SPLITGDX             $set SPLITGDX          0

$setglobal GDXSUFFIX
$ife %KEEPVENAMES%==1 $setglobal GDXSUFFIX %GDXSUFFIX%_jacobian
$ife %KEEPVENAMES%==0 $setglobal GDXSUFFIX %GDXSUFFIX%_noVEnames
$ife %KEEPUELS%==0    $setglobal GDXSUFFIX %GDXSUFFIX%_noUELs


* ==== block mappings ====

$EVAL numberYearBlocksEval card(years)
$EVAL yearsBlockSize ceil(card(years)/%numberYearBlocksEval%)
SET yearsHelper / yH1*yH%yearsBlockSize% /;
SET yearsBlocks / yB1*yB%numberYearBlocksEval% /;
SET yearsBlockMappingHelper(yearsBlocks, yearsHelper, years) / ( #yearsBlocks . #yearsHelper ) : #years /;
SET yearsBlockMapping(yearsBlocks, years);
option yearsBlockMapping<yearsBlockMappingHelper;

$EVAL numberTimeBlocksEval ceil(%numberTimeBlocks%)
$EVAL timeModelBlockSize card(timeModel)/%numberTimeBlocks%
SET timeModelBlocks / tmB1*tmB%numberTimeBlocksEval% /;
SET timeBlockMapping(timeModelBlocks, timeModel);
timeBlockMapping(timeModelBlocks, timeModel)$(ORD(timeModelBlocks) 
    = CEIL(ORD(timeModel) * %numberTimeBlocks% / CARD(timeModel))) = yes;
    
$EVALGLOBAL lastBlock %numberTimeBlocksEval%*%numberYearBlocksEval%
SET blocks / bl1*bl%lastBlock% /;
SET blocksToCalc(blocks) / bl1*bl%lastBlock% /;
SET blockSelected(blocks);

SET blockMapping(blocks,yearsBlocks,timeModelBlocks) / #blocks : ( #yearsBlocks . #timeModelBlocks ) /;
SET blockAssignmentsHelper(blocks,yearsBlocks,timeModelBlocks,years,timeModel);
blockAssignmentsHelper(blocks,yearsBlocks,timeModelBlocks,years,timeModel)
    $( blockMapping(blocks,yearsBlocks,timeModelBlocks) 
        AND yearsBlockMapping(yearsBlocks, years) 
        AND timeBlockMapping(timeModelBlocks, timeModel) ) 
    = yes;

SET blockAssignments(blocks,years,timeModel);
option blockAssignments < blockAssignmentsHelper;

blockAssignments(blocks,years,timeModel)
    $(NOT yearsToCalc(years) OR NOT timeModelToCalc(timeModel)) 
    = no;
option blocksToCalc < blockAssignments;

SET blockAssignments_time(blocks,timeModel);
option blockAssignments_time < blockAssignments;

SET blockAssignments_years(blocks,years);
option blockAssignments_years < blockAssignments;

$offorder
SCALAR annot_blockLast;
annot_blockLast = card(blocksToCalc) + 2;

PARAMETER annot_blockStage(timeModel,years);
PARAMETER annot_blockStage_x(years,timeModel);
annot_blockStage_x(yearsToCalc,timeModelToCalc) 
    = sum(blockAssignments(blocksToCalc,yearsToCalc,timeModelToCalc), ord(blocksToCalc)) + 1;
option annot_blockStage < annot_blockStage_x;
$onorder


* ==== annotation helpers ====

SET accouting_indicatorsFromTime(indicator);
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

converter_activity.stage(timeModelToCalc,nodesModel,yearsToCalc,converter_techs,vintage,activity)
        $converter_usedTechAct(nodesModel,yearsToCalc,converter_techs,vintage,activity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_activityUpperLimit.stage(timeModelToCalc,nodesModel,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModel,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_activityLowerLimit.stage(timeModelToCalc,nodesModel,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModel,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
    
sourcesink_flow.stage(timeModelToCalc,nodesModel,yearsToCalc,sourcesink_techs,commodity)    
        $sourcesink_enabled(nodesModel,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_sourcesink_useFixedProfile.stage(timeModelToCalc,nodesModel,yearsToCalc,sourcesink_techs,commodity)
        $sourcesink_enabled(nodesModel,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_sourcesink_useLowerProfile.stage(timeModelToCalc,nodesModel,yearsToCalc,sourcesink_techs,commodity)
        $sourcesink_enabled(nodesModel,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_sourcesink_useUpperProfile.stage(timeModelToCalc,nodesModel,yearsToCalc,sourcesink_techs,commodity)        
        $sourcesink_enabled(nodesModel,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_sourcesink_useFixedSum.stage(nodesModel,yearsToCalc,sourcesink_techs,commodity)
        $sourcesink_enabled(nodesModel,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockLast;
Eq_sourcesink_useLowerSum.stage(nodesModel,yearsToCalc,sourcesink_techs,commodity)
        $sourcesink_enabled(nodesModel,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockLast;
Eq_sourcesink_useUpperSum.stage(nodesModel,yearsToCalc,sourcesink_techs,commodity)        
        $sourcesink_enabled(nodesModel,yearsToCalc,sourcesink_techs,commodity) 
    = annot_blockLast;
 
storage_level.stage(timeModelToCalc,nodesModel,yearsToCalc,storage_techs,vintage,commodity)
        $storage_usedTechCom(nodesModel,yearsToCalc,storage_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_storage_levelLowerLimit.stage(timeModelToCalc,nodesModel,yearsToCalc,storage_techs,vintage,commodity)
        $storage_usedTechCom(nodesModel,yearsToCalc,storage_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc); 
Eq_storage_levelUpperLimit.stage(timeModelToCalc,nodesModel,yearsToCalc,storage_techs,vintage,commodity)
        $storage_usedTechCom(nodesModel,yearsToCalc,storage_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc); 

transport_flow.stage(timeModelToCalc,nodesModel,nodesModel_a,yearsToCalc,transport_techs,vintage,commodity)
        $transport_usedTechCom(nodesModel,nodesModel_a,yearsToCalc,transport_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_transport_flowLowerLimit.stage(timeModelToCalc,nodesModel,nodesModel_a,yearsToCalc,transport_techs,vintage,commodity)
        $transport_usedTechCom(nodesModel,nodesModel_a,yearsToCalc,transport_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_transport_flowUpperLimit.stage(timeModelToCalc,nodesModel,nodesModel_a,yearsToCalc,transport_techs,vintage,commodity)
        $transport_usedTechCom(nodesModel,nodesModel_a,yearsToCalc,transport_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc);

Eq_balance_commodites.stage(timeModelToCalc,nodesModel,yearsToCalc,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_balance_commodites.stage(timeModelToCalc,nodesModel,yearsToCalc,commodity)
    $( balance_usedStorage(nodesModel,yearsToCalc,commodity)
        AND timeModelLinked(timeModelToCalc) )        
    = annot_blockLast;
    
Eq_accounting_indicatorCalc.stage(accRegions,accYears,indicator)
        $( activeIndicators(accRegions,accYears,indicator)
            AND accouting_indicatorsFromTime(indicator) )
    = annot_blockLast;


* ==== write jacobian ====
yearsSel(years)$yearsToCalc(years) = yes;
timeModelSel(timeModel)$timeModelToCalc(timeModel) = yes;
nodesModelSel(nodesModel)$nodesModelToCalc(nodesModel) = yes;

if (sum(nodesModelSel, 1)>10 or sum(timeModelSel, 1)>50,
   option limrow=0, limcol=0, solprint=off;
else
   option limrow=100000, limcol=100000;
);

$setenv GDXCOMPRESS 1

option LP = ConvertD;
miso.optfile = 1;
$onecho > convertd.opt
jacobian miso%GDXSUFFIX%.gdx
$offecho

if (opti_sense<0,
Solve Miso minimizing accounting_objective using LP;
else
Solve Miso maximizing accounting_objective using LP;
);


* ==== write check and split jacobian ====

$IFTHENE.checkanno %CHECKANNO%==1 
SCALAR maxStages; maxStages = sum(blocksToCalc, 1) + 2;
$offlisting
$include 'methods_checkanno.gms'
$onlisting
put_utility 'shell' / 'gams %gams.scrDir%checkanno.gms profile=%gams.profile% --jacFileName=miso%GDXSUFFIX%.gdx lo=4 --maxStages=' maxStages:0:0 ' --skipFix=1';
$ENDIF.checkanno

$IFTHENE.splitgdx %SPLITGDX%==1 
SCALAR nbBlocks; nbBlocks = sum(blocksToCalc, 1) + 1;
execute "mkdir __blocks"
execute "mv miso%GDXSUFFIX%.gdx __blocks/."
put_utility 'shell' / ' gmschk -T -X -g %gams.sysdir% ' nbBlocks:0:0 ' __blocks/miso%GDXSUFFIX%.gdx';
execute "rm __blocks/miso%GDXSUFFIX%.gdx"
execute "rm __blocks/miso%GDXSUFFIX%.map"
$ENDIF.splitgdx
