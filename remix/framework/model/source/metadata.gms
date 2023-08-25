$log ### Metadata ###

$log Using REMix version %remixversion%
$call 'printf "remix_version . \"%remixversion%\"\n" > %gams.scrdir%%system.dirsep%metadata';

$log Using GAMS version %system.GamsReleaseMaint%
$call 'printf "gams_version . \"%system.GamsReleaseMaint%\"\n" >> %gams.scrdir%%system.dirsep%metadata';

$log Using data directory %datadir% and scenario directory %scendir%
$call 'printf "timestamp . \"%system.DATE% %system.TIME%\"\n" >> %gams.scrdir%%system.dirsep%metadata';

$log Using framework path %sourcedir%
$call 'printf "framework_path . " >> %gams.scrdir%%system.dirsep%metadata';
$call 'echo "%sourcedir%" >> %gams.scrdir%%system.dirsep%metadata';
* $call 'printf "framework_branch . \"" >> %gams.scrdir%%system.dirsep%metadata';
* $call 'cd %sourcedir% && git branch --show-current >> %gams.scrdir%%system.dirsep%metadata';
* $call 'printf "\"\n" >> %gams.scrdir%%system.dirsep%metadata';
$call 'printf "framework_hash . " >> %gams.scrdir%%system.dirsep%metadata';
$call 'cd %sourcedir% && git rev-parse HEAD >> %gams.scrdir%%system.dirsep%metadata';

$log Using project path %datadir%%scendir%
$call 'printf "project_path . " >> %gams.scrdir%%system.dirsep%metadata';
$call 'echo "%datadir%/%scendir%" >> %gams.scrdir%%system.dirsep%metadata';
$call 'printf "project_hash . " >> %gams.scrdir%%system.dirsep%metadata';
$call 'cd %datadir%%system.dirsep%%scendir% && git rev-parse HEAD >> %gams.scrdir%%system.dirsep%metadata';

set metadata(*,*) /
$include "%gams.scrdir%%system.dirsep%metadata"
/;