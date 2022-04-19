---
title: Requirements
lang: en-US
---

# Requirements

For the installation of REMix the following software installations are required:
- GAMS (version 34.1 or above)
- Python 3.6 (or Anaconda/Miniconda to manage multiple Python environments)


## Activating the GAMS license

Make sure the GAMS license file gamslice.txt is placed in the GAMS installation directory at `C:\GAMS\win64\version#\` or `C:\GAMS\version#\` for newer versions.
You can get the latest GAMS license file from the [REMix-Teamsite](https://teamsites.dlr.de/tt/REMix/Freigegebene%20Dokumente/01_ergaenzende_Dokumente/02_GAMS-Lizenz/) 
and save it to the GAMS directory.

To check if GAMS is working correctly you can open a terminal and enter "gams". This should prompt the following lines of code:

``` bash
*** GAMS Base Module 34.1.0 r644dbd9 Released Jan 29, 2021 WEI x86 64bit/MS Window
[...]
*** The installed license is valid.
*** Maintenance expiration date (GAMS base module): Nov 19, 2020
*** Status: Normal completion
```

## Adding GAMS as environment variable

To use the python package gdxpandas you need to additionally set environment variables. Search in the Windows menu for "Edit environment variables for your account" or "Umgebungsvariablen für dieses Konto bearbeiten" depending on your language settings. In the upper part, create a new user variable called "GAMS_DIR" and give it the value "C:\GAMS\version#;C:\GAMS\version#\gbin" replacing "#" with your installed version of GAMS.

## Syntax highlighting for Notepad++

You can enable the GAMS syntax highlighting in Notepad++ via the settings: Languages/User-defined language/Define your language... 
Click the "Import" button and open the link: https://gitlab.dlr.de/miso/docs/-/blob/master/misc/GAMS_syntax_highlight.xml

This should be confirmed by a message that the import was successful. Now restart Notepad++ and open a .gms file to see the GAMS syntax highlighting.
