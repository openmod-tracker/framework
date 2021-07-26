
$onVerbatim
$iftheni.method %method%==pips

* ==== global options ====
$if not set timeblocks  $set timeblocks  2190
$if not set checkanno   $set checkanno   1
$if not set splitgdx    $set splitgdx    0
$if not set gdxname     $set gdxname     miso
$if not set keepvenames $set keepvenames 1
$if not set keepuels    $set keepuels    1
$if not set blockdir    $set blockdir    __blocks
$if not set writelp     $set writelp     0
$if not set writemps    $set writemps    0

$setglobal gdxsuffix
$ife %keepvenames%==1 $setglobal gdxsuffix %gdxsuffix%_jacobian
$ife %keepvenames%==0 $setglobal gdxsuffix %gdxsuffix%_noVEnames
$ife %keepuels%==0    $setglobal gdxsuffix %gdxsuffix%_noUELs

$setEnv GDXCONVERT v7
$setEnv GDXCOMPRESS 1
$offVerbatim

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
timeBlockMapping(timeModelBlocks, timeModel)$(ord(timeModelBlocks) 
    = ceil(ord(timeModel) * %timeBlocks% / card(timeModel))) = yes;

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
    $(not yearsToCalc(years) or not timeModelToCalc(timeModel)) 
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

set accouting_indicatorsFromTime(accNodesModel,accYears,indicator);
accouting_indicatorsFromTime(accNodesModel,accYears,indicator)
    $( sum ((nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity) 
                $(accounting_converterActivity(indicator,converter_techs,vintage,activity,"perActivity")
                    and converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
                    and sameas(nodesModelToCalc,accNodesModel)
                    and sameas(yearsToCalc,accYears)), 1 ) > 0
      or sum ((nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity) 
                $(accounting_sourcesinkFlow(indicator,yearsToCalc,sourcesink_techs,commodity,"perFlow")
                    and sourcesink_enabled(nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)
                    and sameas(nodesModelToCalc,accNodesModel)
                    and sameas(yearsToCalc,accYears)), 1 ) > 0
    ) = yes;

set timeModelLinked_helper(blocks,timeModel);
set timeModelLinked(timeModel);
timeModelLinked_helper(blocks,timeModelToCalc)
    $(blockAssignments_time(blocks,timeModelToCalc) xor blockAssignments_time(blocks,timeModelToCalc--1)) = yes;
option timeModelLinked<timeModelLinked_helper;


* ==== annotation ====

converter_unitsOnline.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
converter_unitsOnline_MIP.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
converter_activity.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity)
        $converter_usedTechAct(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
converter_unitsUsingActivity_MIP.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity)
        $converter_usedTechAct(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);

Eq_converter_unitsOnline.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_unitsOnlineMIP.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_unitsOnlineUC.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_activityUpperLimit.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_activityLowerLimit.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_activityFixedLimit.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_noOnlineIdle.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_minUptime.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_minDowntime.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_activityUpperLimitPartLoad.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity)
        $converter_usedTechAct(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_activityLowerLimitPartLoad.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity)
        $converter_usedTechAct(nodesModelToCalc,yearsToCalc,converter_techs,vintage,activity) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
    
Eq_converter_activityStartups.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_activityShutdowns.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage) 
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_converter_activityStartups.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $(converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
            and timeModelLinked(timeModelToCalc))
    = annot_blockLast;
Eq_converter_activityShutdowns.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,converter_techs,vintage)
        $(converter_usedTech(nodesModelToCalc,yearsToCalc,converter_techs,vintage)
            and timeModelLinked(timeModelToCalc)) 
    = annot_blockLast;


sourcesink_flow.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,sourcesink_techs,commodity)    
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
storage_in.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
        $storage_usedTechCom(nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
storage_out.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
        $storage_usedTechCom(nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc);

Eq_storage_levelLowerLimit.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
        $storage_usedTechCom(nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc); 
Eq_storage_levelUpperLimit.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
        $storage_usedTechCom(nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc); 
 
Eq_storage_levelBalance.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
    $balance_usedStorage(nodesModelToCalc,yearsToCalc,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
Eq_storage_levelBalance.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,storage_techs,vintage,commodity)
    $(balance_usedStorage(nodesModelToCalc,yearsToCalc,commodity)
        and timeModelLinked(timeModelToCalc))
    = annot_blockLast;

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

$onVerbatim
$iftheni.opfmethod %opfmethod%==kirchhoff
$offVerbatim
set grid_segments_sub(years,gridSegments);
grid_segments_sub(yearsToCalc,gridSegments) 
    = sum((linksModelToCalc,transport_techs,vintage)
            $(transport_usedTech(linksModelToCalc,yearsToCalc,transport_techs,vintage)
                and gridSegments_dcopf(linksModelToCalc,transport_techs,gridSegments)), 1); 

Eq_transport_dcopf_cycleFlows.stage(timeModelToCalc,yearsToCalc,cycles,gridSegments) 
   $grid_segments_sub(yearsToCalc,gridSegments)
    = annot_blockStage(timeModelToCalc,yearsToCalc); 
    
$onVerbatim
$elseifi.opfmethod %opfmethod%==angle
$offVerbatim
transport_dcopf_voltageAngle.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,gridSegments)
    $sum((linksModelToCalc)$transport_incidenceSegments(nodesModelToCalc,linksModelToCalc,yearsToCalc,gridSegments), 1)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
    
Eq_transport_dcopf_angleFlows.stage(timeModelToCalc,linksModelToCalc,yearsToCalc,gridSegments)
    $sum((transport_techs,vintage)$(transport_usedTech(linksModelToCalc,yearsToCalc,transport_techs,vintage) 
                            and gridSegments_dcopf(linksModelToCalc,transport_techs,gridSegments)), 1)
    = annot_blockStage(timeModelToCalc,yearsToCalc);
    
$onVerbatim
$endif.opfmethod
$offVerbatim

Eq_balance_commodites.stage(timeModelToCalc,nodesModelToCalc,yearsToCalc,commodity)
    = annot_blockStage(timeModelToCalc,yearsToCalc);

Eq_accounting_indicatorCalc.stage(accNodesModel,accYears,indicator)
        $activeIndicators(accNodesModel,accYears,indicator)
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
miso.holdFixed = 1;

$onVerbatim
$if not dexist %blockdir% $ifi "%system.fileSys%"=="msnt" execute "mkdir %blockdir%"
$if not dexist %blockdir% $ifi "%system.fileSys%"=="unix" execute "mkdir -p %blockdir%"
file opt / "%gams.optdir%convertd.opt" /;
put opt;
put "jacobian %blockdir%/%gdxname%%gdxsuffix%.gdx" /;
$ife %WRITELP%==1 put "cplexLP %blockdir%/%gdxname%%gdxsuffix%.lp" /;
$ife %WRITEMPS%==1 put "cplexMPS %blockdir%/%gdxname%%gdxsuffix%.mps" /;
putclose;
$offVerbatim

* Always calculate all yearsToCalc
yearsSel(years) = no;
yearsSel(years)$yearsToCalc(years) = yes;
yearsToFix(years)$(years.val < smin(years_a$yearsSel(years_a), years_a.val)) = yes;
accYearsToFix(accYears)$(sum(years$(sameas(years,accYears) and years.val < smin(years_a$yearsSel(years_a), years_a.val)), 1) > 0) = yes;
timeModelSel(timeModel)$timeModelToCalc(timeModel) = yes;
nodesModelSel(nodesModel)$nodesModelToCalc(nodesModel) = yes;

* Fix variables before yearsToCalc
converter_unitsBuild.fx(nodesModelToCalc,yearsToFix,converter_techs,vintage) 
    = converter_unitsBuild.l(nodesModelToCalc,yearsToFix,converter_techs,vintage);
converter_unitsDecom.fx(nodesModelToCalc,yearsToFix,converter_techs,vintage) 
    = converter_unitsDecom.l(nodesModelToCalc,yearsToFix,converter_techs,vintage);
storage_unitsBuild.fx(nodesModelToCalc,yearsToFix,storage_techs,vintage)     
    = storage_unitsBuild.l(nodesModelToCalc,yearsToFix,storage_techs,vintage);
storage_unitsDecom.fx(nodesModelToCalc,yearsToFix,storage_techs,vintage)     
    = storage_unitsDecom.l(nodesModelToCalc,yearsToFix,storage_techs,vintage);
transport_linesBuild.fx(linksModelToCalc,yearsToFix,transport_techs,vintage) 
    = transport_linesBuild.l(linksModelToCalc,yearsToFix,transport_techs,vintage);
transport_linesDecom.fx(linksModelToCalc,yearsToFix,transport_techs,vintage) 
    = transport_linesDecom.l(linksModelToCalc,yearsToFix,transport_techs,vintage);

accounting_indicator.fx(accNodesModel,accYearsToFix,indicator)
    = accounting_indicator.l(accNodesModel,accYearsToFix,indicator);

* miso.holdFixed = 1;

if (opti_sense<0,
solve miso minimizing accounting_objective using MIP;
else
solve miso maximizing accounting_objective using MIP;
);


* ==== check and split jacobian ====

$onVerbatim
$ifthene.checkanno %CHECKANNO%==1
scalar maxStages; maxStages = sum(blocksToCalc, 1) + 2;
put_utility 'shell' / 'gams %gams.scrDir%checkanno.gms profile=%gams.profile% --jacFileName=%BLOCKDIR%/%GDXNAME%%GDXSUFFIX%.gdx lo=4 --maxStages=' maxStages:0:0 ' --skipFix=1';
$endif.checkanno

$ifthene.splitgdx %SPLITGDX%==1
scalar nbBlocks; nbBlocks = sum(blocksToCalc, 1) + 1;
scalar nbFiles; nbFiles = nbBlocks + 100;
put_utility 'shell' / 'ulimit -S -n ' nbFiles:0:0 '; gmschk -T -X -g %gams.sysdir% ' nbBlocks:0:0 ' %BLOCKDIR%/%GDXNAME%%GDXSUFFIX%.gdx';
execute "rm %BLOCKDIR%/%GDXNAME%%GDXSUFFIX%.gdx"
execute "rm %BLOCKDIR%/%GDXNAME%%GDXSUFFIX%.map"
$endif.splitgdx

$endif.method
$offVerbatim
