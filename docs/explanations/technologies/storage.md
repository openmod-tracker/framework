---
title: "Electric and Heat Storage"
lang: en-US
---

# Electric and Heat Storage

Energy system storage technologies are crucial sources of flexibilities in the energy system and hence essential in energy system optimization. 
Commonly modelled technologies are lithium-ion batteries, pumped hydro storage and hydrogen tank storage. 

In the following, basic aspects and features of modelling energy storage in REMix-MISO are explained for a linear programming problem. 
Additional features like [Mixed Integer Programming aka MIP ](../methods/advanced_method_MIP.md) that allow advanced modelling of energy storage technologies, are not discussed here. 

## Modelling in REMix

According to the overall structure of REMix-MISO, a storage technology can be divided into a converter part and a storage part. 
This is illustrated in the following example:

![Explanatory text.](../img/pix.png)

The storage part can be understood as a reservoir storing energy. It is just the storage part that is represented by a *storage_tech* modelled in REMix. So, the storage technology as to be declared in the *set_storage_techs.dat* file. 

The converter part performs the **charging** and **discharging** activity and converts energy from one form to the form stored and vice versa. While modelling, it is important to specify the converter part specifically as a **converter_techs** in the *set_converter_techs.dat* even if it refers to the same technology entity in a physical sense, just as in the example or Li-Ion Battery above. This decoupling adds a flexibility that is particularly important if multiple technologies can be provide the same commodity for storage or if the charging and discharging technologies are different. 
For example : in hydrogen storage. The electrolyzer is associated only with charging as it converts electricity to hydrogen. The discharging is performed by the fuel cell. 
The activities of *charging* and *discharging* are also declared as set elements in the *set_activities.dat* file. 

To characterise storage completely, another important element to specify is the **commodity** . As commodities refer to energy-carriers, all the commodities stored and converted by the storage and converter technologies respectively must be included in the list of commodities in *set_commodities.dat*
Due to these multiple requirements for characterizing storage , many electricity and thermal storage technologies can be modelled in the same way in REMix. 

##Data

In this part, the data that is required for modeling storage is listed and explained for the use-case of a coal power plant. Further optional features can be found in [modules](../modules/core_converter.md).

>following is just explanatory text and should be updated

For energy storage, time independent technical parameters like lifetime, rate of self discharge , reservoir size and limitations on storage levels can be explicitly specified and they reflect in the available storage capacity at any time step. 

To mark the limits on charging and discharging, time series of storage level factors indicating an upper, lower or fixed bounds can be set. This is useful in problems where it is important to maintain a certain level of storage for a short or long duration. 

As for all technologies, the energy capacity for a storage technology and the corresponding converter capacity for every node region modelled can be predefined in the input or determined by a lower and upper bound. Additionally, it is possible to prevent expansion of capacity completely or limit expansion upto a certain extent in a year. 

>Electric Vehicles are also modelled like storage technologies . More information can be found [here](electric_vehicles.md) 



 



