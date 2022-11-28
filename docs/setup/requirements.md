---
title: Requirements
lang: en-US
---

# Requirements

For the installation of REMix the following software installations are required:
- GAMS (version 37 or above)
- Python >=3.7 (or Anaconda/Miniconda/Miniforge (mamba) to manage multiple Python environments)


## Activating the GAMS license

Make sure the GAMS license file `gamslice.txt` is placed in the GAMS installation directory at `C:\GAMS\VERSION#\`.
You can get the latest GAMS license file from the [REMix teamsite](https://teamsites.dlr.de/tt/REMix/Freigegebene%20Dokumente/01_ergaenzende_Dokumente/02_GAMS-Lizenz/) and save it to your local GAMS directory.

To check if GAMS is working correctly you can open a Git Bash and enter `gams`. This should prompt something similar to the following lines of code:

``` bash
--- Job ? Start 05/31/22 16:54:45 38.2.1 96226ea8 WEX-WEI x86 64bit/MS Windows
***
*** GAMS Base Module 38.2.1 96226ea8 Feb 19, 2022          WEI x86 64bit/MS Window
***
*** GAMS Development Corporation
*** 2751 Prosperity Ave, Suite 210
*** Fairfax, VA 22031, USA
*** +1 202-342-0180, 1 202-342-0181 fax
*** support@gams.com, www.gams.com
***
*** GAMS Release     : 38.2.1 96226ea8 WEX-WEI x86 64bit/MS Windows
*** Release Date     : Feb 19, 2022
*** To use this release, you must have a valid license file for
*** this platform with maintenance expiration date later than
*** Jan 31, 2022
*** System Directory : C:\GAMS\38\
***
*** License          : C:\GAMS\38\gamslice.txt
*** Large MUD - 20 User License                    S210930|0002AI-GEN
*** DLR, Institut fuer Technische Thermodynamik
*** DC6621  01CP
*** License Admin: Yvonne Scholz, yvonne.scholz@dlr.de
***
*** Licensed platform                             : Generic popular platforms
*** The installed license is valid.
*** Maintenance expiration date (GAMS base module): Nov 24, 2022
*** Note: For solvers, other expiration dates may apply.
*** Run gamslib model licememo for more details.
*** Status: Normal completion
--- Job ? Stop 05/31/22 16:54:45 elapsed 0:00:00.005
```

## Adding GAMS as environment variable

You need to additionally set environment variables. Search in the Windows menu for `Edit environment variables for your account` or `Umgebungsvariablen für dieses Konto bearbeiten` depending on your language settings. In the upper part, create a new user variable called `GAMS_DIR` and give it the value `C:\GAMS\VERSION#;C:\GAMS\VERSION#\gbin` replacing `VERSION#` with your installed version of GAMS.

Make sure that `C:\GAMS\VERSION#` is also added to the environment variable `PATH`. Usually it is added during installation of GAMS, but sometimes it is not. You can do that, but just adding the `GAMS_DIR` variable created before. In Windows, you can do that by adding a line to `Path containing` `%GAMS_DIR%` (which is referring to the variable between the percent signs).
