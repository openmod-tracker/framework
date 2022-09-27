# Changelog

## [Development](https://gitlab.dlr.de/remix/framework)



## [0.7.0](https://gitlab.dlr.de/remix/framework/-/releases/0.7.0)

### Feature changes

-   Significant overhaul of documentation and tutorials
-   Implementation of a method to generate pareto fronts (\- \- method=pareto, \- \- paretopoints=3, \- \- paretofactor=1.05)
-   Moved resilience to a separate branch in preparation for the OS release

### Technical changes

-   Repository size has been reduced via git filter-repo
-   Several changes to rebrand as REMix
    -   model folder has been renamed to source
    -   miso/miso-plain renamed to remix/framework
-   Python functionality moved to more performant package gamstransfer for reading gdx files
-   Testing now provides a diff.json file which is uploaded to the artifacts
-   Added fallback for projects still using sourcesink_timeseries instead of sourcesink_profile
-   Added option to load and inherit csv files instead of dat files
-   Significant changes to the remixclasses workflow

### Breaking changes to input

-   storage_levelProfile now uses years instead of vintage for the input data

### Breaking changes to output

-   None

### Manually updated tests

-   Fixed storage_levelProfile input data for the corresponding testcase

### Breaking changes to input:

- storage_levelProfile now uses years instead of vintage for the input data


## [0.6.1](https://gitlab.dlr.de/remix/framework/-/releases/0.6.1)

### Feature changes

-   Last tag before project duplication and git-filter repo size reduction

### Technical changes

-   Updated remixclasses.py
-   Separated plotting functions for maps which requires the basemap Python package

### Breaking changes to input

-   None

### Breaking changes to output

-   None

### Manually updated tests

-   None

## [0.6.0](https://gitlab.dlr.de/remix/framework/-/releases/0.6.0)

### Feature changes

-   Minor documentation updates

### Technical changes

-   Code cleanup done especially for the included Python files
-   r2a gdx symbols deactivated as default
-   Switched the testing framework from gdx to json files to avoid versioning of binaries
-   Testing by default only consideres symbols without timesseries. To enable testing for timeseries add them to the testcase specific check_symbols list.

### Breaking changes to input

-   unitsDelta has been removed from the input files - this should be preferrably modelled using the accounting functionality.
-   changed file name for source sink input from sourcesink_timeseries.dat to sourcesink_profile.dat to be in line with the wording of converter profiles and storage profiles.

### Breaking changes to output

-   postcalc no longer reports accYears (e.g. horizon) information for components. Accounting symbols are unaffected by this change
-   switched set dimensions for transport symbols in the output gdx from (nodesModel, nodesModel_a) to (nodesModel_start, nodesModel_end) to be more explanatory
-   switched set dimensions for the map_accountingNodes symbol in the output gdx from (accNodesModel, accNodesModel_a) to (accNodesModel_aggregation, accNodesModel) to be more explanatory

### Manually updated tests

-   (Modified) All testcases have changed due to the switch from gdx to json file formats.

## [0.5.0](https://gitlab.dlr.de/remix/framework/-/releases/0.5.0)

### Feature changes

-   Documentation and Tutorials is now hosted alongside the model code.
-   Tutorials have been significantly reworked to allow for running them with and without jupyter notebooks.
-   Performance metrics (currenlty only runtime) are now also tested for via the gitlab runner.
-   Significant expansion of storage modelling introducing degradation in storage capacity, limits on E- and C-rates, storage cycles and much more.
-   Introduction of technical documentation in the form of docsstrings. Lines starting with "* //" will be automatically be parsed as markdown-code and added to the hosted documentation page.
-   Technical documentation now includes a representation of the model equations via the docstrings ("* // {equ_name}") a similar feature has been introduced for input tables (GAMS parameters).
-   BSD-3 License and SPDX markers are now in the code.

### Technical changes

-   Several redundant dollar conditions have been removed from the unit balancing equations as well as old balancing equation.
-   Testing via pytest has been changed to run in parallel, reducing overall testing times.
-   Changed PIPS interface from convertd to convert using the new options --gdxuels and --gdxnames.
-   Proper annotaton of MIP converter features.
-   Added option clear statements and set solvelink to 0 to reduce overall memory demand.
-   Embedded Python code has been refactored and is now stored in the model/pytools directory.

### Breaking changes to input

None

### Breaking changes to output

-   Most output parameters now report for accouting regions (accNodes) in addition to model regions (nodesModel).

### Manually updated tests

-   (New) Testcases on new storage functionalites.
-   (Modified) Updated various non-deterministic testcases due to switch to GAMS 39 and CPL

## [0.4.0](https://gitlab.dlr.de/remix/framework/-/releases/0.4.0)

### Feature changes

-   Working implementation of path optimization 🎉 This includes carbon budgets, socioeconomic discount rates, investment limitations on power plants and much more! Also the carbon budget testcase sucessfully runs with PIPS-IPM++.
-   The reporting of the extended indicator accounting allows for the calculation of all indicators on a per region, per year, and per technology basis.

### Technical changes

-   Indicator accounting has been reworked on the input data and equation side. Calculating mapping from indicators to other indicators (and technologies) up front allows generating the minimum number of equations necessary.
-   Region specific technology and fuel costs are now possible as well, this requires a new set dimension in most accounting_*.dat file. The keyword "global" allows setting a value for all model regions, which can be overwritten by a region-specific value.
-   For PIPS for now we still use the converter_unitsTotal instead of converter_unitsOnline as the latter formulation introduces hourly capacity variables for each technology and significantly slows down PIPS - this is currenlty captures with an $ifthen block in the model code.
-   The testing facitlity now allows to exclude certain symbols using the skip_symbols list in the config.yaml file.

### Breaking changes to input

-   Accounting parameters now need a new dimension for the spatial context. The keyword global is also allowed to map indicators to all regions at once (note - this is overwritten by region specific values)
-   indicator_bounds requires a new column endyear to specify how the last year of an optimization frame using one or mulitple years should be weighted in comparison to the previous year intervals.
-   converter_activityProfile previously used a set order of region . technology . vintage - this has been changed to region . year . technology to allow for different feed-in profiles for different year intervals.

### Breaking changes to output

None

### Manually updated tests

-   (Modified) Updated all testcases according to technical changes to input data.
-   (New) Testcase on pathoptimization using carbon budgets for 2020 - 2050 in decade steps.

## [0.3.2](https://gitlab.dlr.de/remix/framework/-/releases/0.3.2)
### Feature changes

None

### Technical changes

-   The data inheritance now uses the set_ and map_ files from the deepest scenario layer. This prevents inheriting data from the top layers and selecting model regions which are not intended to be active.
-   The doformatting routine has been replaced by the command line argument roundts which is disabled by default. When active this new routine checks the maximum chars per line and compares them to the 80k char per line limit of GAMS. It the limit is exceeded the dataframe is rounded to fewer digits and again compared to the limit.
-   gitlab CI now stores the lst, log and diff-gdx in the artefacts to make evaluation of testcases easier

### Breaking changes to input

None

### Breaking changes to output

None

### Manually updated tests

-   (Modified) Updated the test for minimal_lp due to different rounding introduced by the roundts command line argument.
-   New testcase for input data testing of different values and command line arguments.

## [0.3.1](https://gitlab.dlr.de/remix/framework/-/releases/0.3.1)

### Feature changes

-   accounting_converterStartup now provides the new column perRamp (as well as perRampUp and perRampDown) which can be used to associate ramping of converter technologies with indicators. This allows for example the modelling of tear-and-wear rates (TaW) for conventional power plants. Ramping is normalized to the number of power plants
-   accounting_trasportDistance now provides the new columns perFlow (as well as perFlowAlong and perFlowAgainst) to allow additional indicators for flows times distance. This can be used for example when using variable costs for energy transports that additionally consider the distance of the transport line.
-   The magnitude detection in the data inheritance function has been refined. This should provide more accurate results when reading in time series data with a large range between values.

### Technical changes

-   The accounting module has been split up into loading the dat files and the equations. This allows using information on the accounting indicators to dynamically activate the corresponding equations. E.g. ramping rates of converter technologies are only calculated if the rate is either technically limited or associated with additional cost.

### Breaking changes to input

None

### Breaking changes to output

None

### Manually updated tests

-   (Modified) Updated the test for minimal_lp due to different rounding introduced by the fix_magnitude branch.

## [0.3.0](https://gitlab.dlr.de/remix/framework/-/releases/0.3.0)

### Feature changes

-   The *optimize* column for converter capacities, transport lines and storage units is deprecated and replaced by the column *noExpansion*. Setting the binary column noExpansion to 1 prevents the model from building new powerplants (e.g. to model the phase-out of technologies, for a simple python script for optimize-column-removal, ask Alex)

### Technical changes

-   The scenario inheritance now uses two different global sets to configure the data directory and which folder to include for the inheritance
    -   The old structure used *projectdir* which was typically set to "." and *datadir* which included the path to the subfolder for the scenario
    -   The new structure uses *datadir* for the basefolder where data inheritance should be started and *scendir* to specify where data inheritance is finished. *datadir* can now also be an absolute path.

### Breaking changes to input

-   The datadir command line arguments have to be updated. For most purposes it sufficient to replace *datadir* with *scendir*
-   The column optimize is no longer recognized and has to be removed from projects

### Breaking changes to output

None

### Manually updated tests

-   (Modified) Removed all *optimize* columns from the test datasets
-   (Modified) Changed command line arguments from *datadir* to *scendir*

## [0.2.2](https://gitlab.dlr.de/remix/framework/-/releases/0.2.2)

### Feature changes

-   The data files can now be stored independently from the MISO directory by setting the runtime parameter *--project-dir*. Not setting this option will lead to the default behavior as known from previous versions.
-   Simple partial load behavior feature now strictly enforces one operation mode per unit.
-   Converter units can now incur startup costs when the corresponding *accounting_converterStartup.dat* file is given.
-   Storage level profiles can now be determined exogeneously in the *storage_levelProfile.dat*. The options and definitions are similar to the activity profiles defining the storage level relative to the installed capacity. Available profile types are *upper*, *lower*, and *fixed*

### Technical changes

-   Some non-userfacing cleanups and optimizations
-   Capacity calculation fix in the postcalc method
-   Internal preparation for retrofitting of transport lines
-   Transport line reactance fixed
-   Postcalc is automatically disabled when using pips
-   Better handling of time series formating in the inheritance code to avoid the character limit per line in parameter files if possible

### Breaking changes to input

-   Resilience outage profile file structure has changed. Refer to the new test case for an example.

### Breaking changes to output

None

### Manually updated tests

-   (New) Partial load test case for detailed partial mode feature
-   (New) Resilience test case

## [0.2.1](https://gitlab.dlr.de/remix/framework/-/releases/0.2.1)

### Feature changes

-   The iternodes method has been introduced for solving each node independently but in parallel.
-   Extensive work has gone into the testing framework.
    -   New test cases are now automatically detected and run.
    -   Configuration options such as runtime parameters, tolerances, symbols to be checked etc. can be configured via the corresponding YAML-files.
    -   The number of testcases has been increased to cover more of MISO's functionality.
    -   The test framework now offers the --specific runtime parameter to filter testcases to be run. This can be useful when investigating one particular test failure on a local machine.
-   The converter units have received multiple new features such as constraints regarding the load under which activities can be used and unit commitment such as up- and downtime restrictions and the number of unit starts.
-   GDX output now offers more information.
    -   There is a specific CO2 cost indicator, which is always written to the result file.
    -   Detailed converter behavior (partial load and UC) can be written to the GDX file by passing --gdx_mipconverter=1 at runtime.

### Technical changes

-   The default thread configuration is now set to 4 threads to automatically make use of what is pretty common hardware nowadays.
-   C-Plex scaling has been reenabled for the resilience method.
-   SCIP can now be used via the --solver parameter

### Breaking changes to input

-   converter_outageProfile is now used instead of converter_functionalityParam (if no data in converter_outageProfile is present, data from the old file will be used).\
    **ATTENTION: The given values are now interpreted as the fraction of malfunctioning units instead of the units in nominal operation.**
-   transmission_outageProfile is now used instead of transmission_functionalityParam (if no data in transmission_outageProfile is present, data from the old file will be used).\
    **ATTENTION: The given values are now interpreted as the fraction of malfunctioning lines instead of the lines in nominal operation.**

### Breaking changes to output

None

### Manually updated tests

-   (New) minimal_lp: Testing a simple, grid-connected multi-node system after aggregation to two nodes.
-   (New) converter/PartialLoad: Testing the partial load functionality by providing multiple converter activities which can be used in limited load ranges
-   (New) converter/UC_minUpDownTime: Testing constraints on unit up- and downtimes.
-   (New) converter/UC_StartUpLimit: Testing the limit of unit starts per year.