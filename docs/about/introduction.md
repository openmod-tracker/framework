---
title: Introduction
lang: en-US
---

# Introduction

## What is REMix-MISO?
REMix-MISO is a framework for setting up linear optimization models written in GAMS. By framework we mean a collection of mutually compatible source codes required for one particular model, which can be combined in a modular manner. In this way you can reutilize the same modeling concepts (and associated source codes) to address different content focuses based on a common set of available model [features](./features.md).

REMix-MISO is developed for studies in the field of energy system modeling. This means you would usually use it to set up energy system optimization models (however, there are also other applications apart from energy research conceivable). In particular, these energy system optimization models are often characterized as bottom-up models in terms of explicitly modeling different technologies. In addition, these models are resolved on a spatial and a temporal dimension.

The following figure, [based on Cao et al. (2021)](https://doi.org/10.1002/ese3.891), may give an exemplary impression how models created with REMix-MISO can be generally characterized.

<p align="center">  
  <img src="./img/ESOMs.png" height="400">
</p>

## What to model with REMix-MISO?
In practical terms, you can model:
1. the **competition between technologies** which may fulfill the same purpose, e.g., power generation, whereas you get also an answer on **when and where** do I need a particular technology
2. any kind of **transportation problems** where the optimal exchange of a commodity between at least two distinct regions shall be determined
3. any kind of **storage problems** where the optimal balancing for something that is produced and consumed at different points in time shall be determined

### Examples for energy system optimization models based on REMix-MISO
You may consider two use-cases where an optimization model would be helpful. A Model A may be supposed for analyzing the required amount of photovoltaics to reach the European climate targets, whereas another Model B is required for better understanding where in the German power grid the electricity from photovoltaics could be best balanced from controlled charging of battery electric vehicles. 

<p align="center">  
  <img src="../img/framework.png" height="400">
</p>

Both, Model A and Model B can be set up with REMix-MISO. The main difference between them is the input data used.

### Further examples for existing and conceivable models based on REMix-MISO
The availability of appropriate data is the central point you need to care about if you want to set up your own energy system optimization model with REMix-MISO. If you have it, there is a large number of real-world use cases you can investigate. To get started you may want to check out some of our previous projects implemented in REMix-MISO:

- [START-EU](https://gitlab.dlr.de/miso/miso-projects/start-eu) an European model to investigate coupling of energy demand sectors (power, heat, transport) and energy carriers (electricity, green synthetic fuels)
- [NTVR-LCA](https://gitlab.dlr.de/miso/miso-projects/ntvr-lca) a model to analyze the impact of indirect carbon emissions of energy technologies for the transformation of the energy system
- [YSSP](https://gitlab.dlr.de/miso/miso-projects/yssp) a German model of the power sector for analyses on transmission grid level
- [YSSP-resilience](https://gitlab.dlr.de/miso/miso-projects/yssp-resilience) a German model of the power sector focused on outages of power plants and power lines in a multi-stage optimization approach 
- [IEEE-24bus](https://gitlab.dlr.de/miso/miso-projects/ieee-rts-24-bus-system) a generic power system model based on one of the IEEE reliability test cases 
- [REFuels](https://gitlab.dlr.de/miso/miso-projects/refuels) a site specific optimization model for production of green kerosene for the aviation sector in Brazil

Some other potential use cases which may be interesting include:

- A global energy system model to investigate the large scale transformation of the energy sector, e.g., to better understand the role of "bridging technologies" and impacts of importing liquid hydrogen, methanol and ammonia from other world regions
- Energy-water nexus modelling to explore the interrelations between energy technologies and the water sector for example with respect to water electrolysis and desalination of sea water
- A prospective model to analyze the uptake of critical materials for the transformation of the energy system and derive strategies to balance out annual production of materials, recycling and substitutions of technologies

## What does REMix stand for?
Initially, REMix has been the abbreviation for "Renewable energy mix for a sustainable power supply".

## What is the development history of REMix?
After the initial version of the model developed in the PhD thesis of [Yvonne Scholz](http://dx.doi.org/10.18419/opus-2015), several successor models were used, e.g., in the PhD theses of [Diego Luca de Tena](http://dx.doi.org/10.18419/opus-2339), [Daniel Stetter](http://dx.doi.org/10.18419/opus-6855),  [Tobias Fichter](http://dx.doi.org/10.18419/opus-9373). However, all of these models have been kind of stand-alone tools which only their developers could fully understand and develop further. Therefore, a more modular version of the model was developed by Dr. Dominik Heide. This version of REMix is called REMix-OptiMo (Optimization Module - in order to clearly distinguish between the resource data processing with (REMix-)EnDAT and the tool for energy system optimization modeling). The novelty of REMix-OptiMo has been the use of source code versioning (SVN) and the availability of a GUI, called OMaT (OptiMo Management Tool) which was written in C++. A good thing with REMix-OptiMo was that it has been the first modeling framework which was developed and used in a team. However, until this point, REMix was quite focused on the power sector, despite the capability to model sector coupling, e.g., in the PhD thesis of [Hans Christian Gils](http://dx.doi.org/10.18419/opus-6888). For this reason, Manuel Wetzel started the development of REMix-MISO in 2020.

## What does MISO stand for?
There is not an official pharaphrasing of MISO. You may be satisfied with "Modeling framework for integrated energy system optimization". But please, provide alternatives if you have. There is a collection of ideas [here](https://wiki.dlr.de/display/DLRENSYS/REMix-MISO+Pages).
