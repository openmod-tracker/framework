// SPDX-FileCopyrightText: Copyright (c) 2022 German Aerospace Center (DLR)
// SPDX-License-Identifier: BSD-3-Clause


* ==== optimization frames ====

* mapping from optimization frame to years
$eval numYearsToCalc card(yearsToCalc)

$iftheni.resilience %method%==resilience

$eval numOutageEvents card(outage_events)
$eval numOutageEventsPlusOne card(outage_events)+1

parameter outage_lin_time(outage_events);
outage_lin_time(outage_events) = 0;
loop (outage_events,
    outage_lin_time(outage_events) =
        smin((yearsToCalc,timeModel)
            $((sum((nodesModel,converter_techs), converter_outageProfileAll(outage_events,nodesModel,yearsToCalc,converter_techs,timeModel))
             + sum((linksModel,transport_techs), transport_outageProfileAll(outage_events,linksModel,yearsToCalc,transport_techs,timeModel)))
             > 0), ord(timeModel) + card(timeModel) * (yearsToCalc.val - smin(years, years.val)));
);

$iftheni.pathopt %pathopt%==foresight
set optiframe / of1 * of%numOutageEventsPlusOne% /;
set optiframeToCalc(optiframe);

alias(outage_events, outage_events_a);
set map_optiframe_event(optiframe,outage_events);
map_optiframe_event(optiframe,outage_events) = (ord(optiframe) = sum(outage_events_a$(outage_lin_time(outage_events_a) <= outage_lin_time(outage_events)), 1) + 1);

set map_optiframe(optiframe,years);
map_optiframe(optiframe,years) = sum((outage_events,nodesModel,timeModel,converter_techs)$map_optiframe_event(optiframe, outage_events), converter_outageProfileAll(outage_events,nodesModel,years,converter_techs,timeModel))
                                 + sum((outage_events,linksModel,timeModel,transport_techs)$map_optiframe_event(optiframe, outage_events), transport_outageProfileAll(outage_events,linksModel,years,transport_techs,timeModel));
map_optiframe('of1',yearsToCalc) = yes;

set map_optiframe_time(optiframe,timeModel);
alias(timeModel, tm);
map_optiframe_time(optiframe,timeModel) = sum((outage_events,years,nodesModel,converter_techs)$map_optiframe_event(optiframe, outage_events), converter_outageProfileAll(outage_events,nodesModel,years,converter_techs,timeModel))
                                          + sum((outage_events,years,linksModel,transport_techs)$map_optiframe_event(optiframe, outage_events), transport_outageProfileAll(outage_events,linksModel,years,transport_techs,timeModel));
map_optiframe_time(optiframe,timeModel) = sum(tm$(ord(tm) <= ord(timeModel)), map_optiframe_time(optiframe,tm)) and timeModelToCalc(timeModel);
map_optiframe_time('of1',timeModelToCalc) = yes;

$else.pathopt
$abort "When using the resilience method, the only currently supported path optimization mode is 'foresight'."
$endif.pathopt
$offVerbatim

$else.resilience

$eval numYearsToCalc card(yearsToCalc)
set optiframe / of1 * of%numYearsToCalc% /;
set optiframeToCalc(optiframe);

$iftheni.pathopt %pathopt%==foresight
set map_optiframe(optiframe,years) / of1 . #yearsToCalc /;
$elseifi.pathopt %pathopt%==myopic
set map_optiframe(optiframe,years) / #optiframe : #yearsToCalc /;
$elseifi.pathopt %pathopt%==target
set map_optiframe(optiframe,years);
map_optiframe(optiframe, years)$(ord(optiframe) = 1 and years.val = smax(years_a$yearsToCalc(years_a), years_a.val)) = yes;
$else.pathopt
$abort "No valid pathopt mode specified. Use either foresight, myopic or target."
$endif.pathopt
$offVerbatim

$endif.resilience

option optiframeToCalc < map_optiframe;