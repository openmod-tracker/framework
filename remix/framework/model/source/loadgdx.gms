* SPDX-FileCopyrightText: Copyright (c) 2023 German Aerospace Center (DLR)
* SPDX-License-Identifier: BSD-3-Clause

* ==== global settings ====
$if not set capsfromgdx     $setglobal capsfromgdx       None

$iftheni.cfgdx not %capsfromgdx%==None
$log "Loading capacities from file %capsfromgdx%"

$gdxin %capsfromgdx%
$load converter_units, storage_units, transport_lines

DISPLAY converter_units;
$endif.cfgdx