---
title: 'REMix: A GAMS-based framework for optimizing energy system models'
tags:
  - energy systems modelling
  - optimization
  - renewable energy systems

authors:
  - name: Manuel Wetzel
    orcid: 0000-0001-7838-2414
    affiliation: 1
  - name: Eugenio Salvador Arellano Ruiz
    orcid: 0000-0003-2508-3976
    affiliation: 1
  - name: Francesco Witte
    orcid: 0000-0003-4019-0390
    affiliation: 2
  - name: Jens Schmugge
    orcid: 0000-0002-8889-682X
    affiliation: 1
  - name: Shima Sasanpour
    orcid: 0000-0002-7502-6841
    affiliation: 1
  - name: Madhura Yeligeti
    orcid: 0000-0002-9643-465X
    affiliation: 1
  - name: Fabia Miorelli
    orcid: 0000-0001-5095-5401
    affiliation: 1
  - name: Jan Buschmann
    orcid: 0009-0002-8626-8413
    affiliation: 2
  - name: Karl-Kiên Cao
    orcid: 0000-0002-9720-0337
    affiliation: 1
  - name: Niklas Wulff
    orcid: 0000-0002-4659-6984
    affiliation: 1
  - name: Hedda Gardian
    orcid: 0000-0003-1113-0225
    affiliation: 1
  - name: Alexander Rubbert
    orcid: 0000-0001-6621-9900
    affiliation: 1
  - name: Benjamin Fuchs
    orcid: 0000-0002-7820-851X
    affiliation: 1
  - name: Yvonne Scholz
    orcid: 0000-0002-1633-3825
    affiliation: 1
  - name: Hans Christian Gils^[corresponding author]
    orcid: 0000-0001-6745-6609
    affiliation: 1

affiliations:
 - name: German Aerospace Center (DLR), Institute of Networked Energy Systems, Curiestr. 4, 70563 Stuttgart, Germany
   index: 1
 - name: German Aerospace Center (DLR), Institute of Networked Energy Systems, Carl-von-Ossietzky-Straße 15, 26129 Oldenburg, Germany
   index: 2

date: 06 September 2023
bibliography: paper.bib

---

# Summary 

REMix is a framework for modeling energy systems of almost any temporal, spatial, and technological scale and detail. It can be used to model processes of extraction, storage, conversion, transfer
and demand for any commodity, usually representing energy carriers such as electricity, gases, or heat, and to flexibly link them with each other. All processes can be characterized by indicators
such as costs or CO<sub>2</sub> emissions. The mathematical core of the framework allows integer and continuous decision variables and the objective function includes one or more indicators. Energy
system infrastructures can be considered for both economic dispatch as well as capacity expansion planning along either single target years or full infrastructure pathways. Research subjects are
usually regional to continental systems, and their transformation to a climate-neutral energy supply. 

# Statement of need

For policy makers and companies in the energy sector, energy system optimization models are helpful tools for planning the transformation process. Depending on their background, stakeholders have
different main interests such as energy costs, business models, emission reduction targets or security of supply. With this in mind, various energy system modeling frameworks with different design
and implementation have already been published. Among the most established are OSeMOSYS[@Howells2011], oemof-solph[@KRIEN2020100028], PyPSA[@Brown2018], and TIMES[@TIMES2022]. Similarly to these
modeling frameworks, REMix was developed to investigate future energy system designs. It is primarily applied to determine the infrastructure requirements in systems that rely entirely or predominantly
on the use of time-varying renewable energy sources. The view across energy carriers provides in-depth insights into the optimal design of energy systems and enables, for example, an integrated
planning of power and hydrogen infrastructures. While the application focus of REMix to date was on continental or national energy systems, it allows also for consideration of smaller-scale systems.
Earlier versions of the framework were used to build numerous energy system models [@Scholz2012; @Gils2017; @Gils2017a; @Cao2019; @Cao2021; @Scholz2017; @Cebulla2017; @Sasanpour2021; @Gils2021].
They form the basis for the version published here. Its novelty consists in the combination of multiple features required to address current challenges of energy systems research [@Pfenninger2014].
These include the integrative optimization of consistent transformation pathways of sector-coupled systems, multi-criteria optimization and evaluation, and the ability to efficiently compute models
of ever-increasing complexity by its link to the parallel solver PIPS-IPM++ for High Performance Computing. This version of REMix is used in numerous ongoing research projects, including
[@Sesame2022; @UNSEEN2022; @ReMo2022]. Resulting publications include [@Wetzel2022; @Manjunath2020].

![Classification of REMix in the categories of energy system models according to @Cao2021b.](ESOM_scope.pdf)


## Model design

The REMix framework is designed to model highly complex systems in a flexible and user-friendly way based on a data-driven approach. While the mathematical optimization is implemented in GAMS,
the data handling and interfaces are implemented in Python.
Models built in REMix feature a regional, a temporal and a technological dimension. Additionally, networks in high spatial detail can be flexibly aggregated to simplified networks to address
computational complexity. Modeled time intervals are typically defined as years encompassing 8760 time steps, although other temporal resolutions can be implemented. REMix consists of only a
few modules. Their very generic nature facilitates the creation of models to answer a wide range of research questions.

![Structure and logic of REMix models, illustrated by a highly reduced example of a system of photovoltaic plants, battery storage and gas-fired power plants.](JOSS_overview_remix.pdf)

### Technology Modeling

According to the possible abstraction of energy systems, all technologies in REMix are characterized as source, sink, converter, transfer links, or storage of commodities. The corresponding
modules feature techno-economic parameters, limit the technology activity and allow for building and decommissioning of units between different model years.
Sources and sinks allow for flows of commodities into and out of a model's boundaries, e.g. representing exogenous demands, fuel imports, and emissions. Converters allow for the transformation
of any number of input commodities into any number of output commodities. Converters can be given activity profiles to model time-constraint activities such as the availability of variable
renewable energy sources. In contrast to converters, storage reservoirs are defined for one specific commodity. They are usually set up with one or more converters that fill and empty the storage.
The transfer module enables commodity flows between model regions. For electric grids, direct-current optimal power flow (DC-OPF) is implemented as a way of modeling alternating current grids. 
The technology modules are complemented by a balance module that employs a conservation equation for every commodity bus across all model regions and time steps.

### Indicator accounting

The indicator module allows linking the technology components to indicators and defining the objective function. Indicators in REMix are used for general accounting purposes and can be freely defined.
Typically, indicators include both system costs and carbon emission as the most commonly used metrics in energy system modeling. REMix implements a hierarchical indicator model to allow indicators to
either be derived from the individual system components or from other indicators. This allows, for instance, for the separation of cost components into investment, decommissioning, and operational
costs. Any defined indicator can be used in conjunction with any number of model regions and any number of years, to enable e.g. modeling of carbon budgets. Furthermore, indicators can be declared as
variable indicators to allow for slack variables in the indicator accounting model.

### Methods

The objective function is generated by declaring one of the indicators to be either maximized or minimized. The indicator concept of REMix is tailored to enable multi-criteria optimization using
different weight factors in a straightforward fashion. Similarly, models with solution methods for Pareto fronts and modeling to generate alternatives (MGA) can be easily set up. Similar to bounds on
any indicators the objective function is automatically reformulated to a single equation.


# Acknowledgements

The development of REMix was financed through numerous projects. The most important third-party funded projects include UNSEEN (FKZ 03EI1004A), Sesame Seed (FKZ 03EI1021B), ReMoDigital (FKZ 03EI1020B),
Fahrplan Gaswende (FKZ 03EI1030B), Ariadne (FKZ 03SFK5B0), MuSeKo (FKZ 03ET4038B), INTEEVER-II (FKZ 03ET4069A), START (FKZ 03EK3046D), and BEAM-ME (FKZ 03ET4023A), for which we thank the German Federal
Ministry of Economics and Climate Protection and the German Federal Ministry of Education and Research. In addition, funding was provided through various projects implemented as part of the basic funding
of the Helmholtz Association's Energy System Design research program. 

# References