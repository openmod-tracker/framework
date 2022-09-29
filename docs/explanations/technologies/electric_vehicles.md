---
title: "Electric Vehicles"
lang: en-US
---

# Electric Vehicles

Electric vehicles are a major driver for future electricity demand. Their electric load can be shifted in time to some degree so it is important
to explicitly model it. Usually three modes of charging and discharging are separated: Uncontrolled charging (UC), controlled charging (CC) and 
vehicle-to-grid (V2G, discharging back to the grid, thus acting as a small power plant). Types of electric vehicles that are commonly modelled in REMix are battery electric vehicles (BEVs), plug-in hybrid electric vehicles (PHEVs) and fuel cell electric vehicles (FCEVs). Additionally, different vehicle sizes have been separated, only adding to the number of vehicle type and respective profiles. For each vehicle type one set of five profiles has to be supplied. 

In REMix, electric vehicles are modeled according to the following schema using the three converters, one reservoir and one sink as well as the three commodities 'electricity', 'EV stored energy' and 'electricity for driving'. The five profiles constraining the converter activities and the storage level are shown in the schema and additionally listed in Tab. XX  

![Overview on modeling of electric vehicles in REMix.](../img/explanations_EVs_slide.png)

| Profile name 				| Constrainined entity			| Constraint type 	| Unit 	|
| -------------------------	| -----------------------------	| -----------------	| ----- |
| Plugging 					| Charging station (converter)	| Upper bound 		| GW 	|
| Uncontrolled charging 	| Charging station (converter)  | Fixed       		| TWh   |
| Maximum battery energy 	| EV fleet battery (reservoir)	| Upper bound 		| TWh 	|
| Minimum battery energy 	| EV fleet battery (reservoir)	| Lower bound 		| TWh 	|
| Electric drain 			| Fixed (sink)       			| Fixed       		| TWh   |
[Profiles constraining the charging of electric vehicles. If you want to read more on how these profiles can be calculated, visit the [documentation page of VencoPy (Vehicle Energy Consumption in Python)](https://vencopy.readthedocs.io/en/latest/index.html) which we use to calculate those profiles.]

All vehicles (in a specific vehicle class such as small BEVs) are combined to one representative vehicle fleet comprising one set of sink, storage and three converters as well as five constraining profiles.
	
## Electricity from the grid to battery energy 
The connection of the fleet to the grid and thus the fleet's rated capacity varies across the day. This is provided in a profile of absolute fleet connection to the grid in GW defining the maximum electric flow from the grid to the vehicle fleet. It is a upper bound limit to the converter of controlled charging converting the commodity 'electricity' to the commodity 'EV energy stored'.
Part of the charged electricity cannot be shifted because parking times are shorter than required to charge the respective battery to it's full capacity. This part is provided to REMix in the uncontrolled charging profile in TWh per timestep representing a fixed electricity demand from the grid and a fixed inflow to the battery. Electric losses between grid and battery are accounted for so that the demand from the grid is higher than the electric feed-in to the battery. In REMix, uncontrolled charging is represented by a converter with a fixed activity profile. 
The activity of the controlled charging converter is determined in the REMix optimization subject to the constraints described above. 

## The fleet battery
The fleet battery is a model concept comprising all vehicles of a specific vehicle type. Thus, it's capacity ammounts to the the sum of all vehicle batteries of that vehicle type. Trips that follow a parking and potential plugging situation have to be possible with the battery level. This is ensured by the minimum battery level profile giving a battery level for every hour. Adversely, the battery cannot be completely filled at each time since vehicles are driving and often parking at locations without charging stations. The maximum battery level profile models the case of every vehicle of the fleet charging as soon as it connects with the full rated power until the battery is filled or the next trip is taken. These two profiles form lower and upper bound for the fleet battery level. They are given [in absolute units of TWh].  
The fleet battery has a pre-defined feed-in through uncontrolled charging and a pre-defined outflow (both optimization parameters not variables) from the battery to the respective electric motors. 

## Battery energy to driving demand
The converter from fleet battery to electric demand for driving translates the commodity 'EV stored energy' into 'electricity for driving'. It has a fixed time series, pre-defined by the electric drain profile for each timestep. This timeseries defines the amount of energy that is drained from the fleet battery in every timestep. 

## Cost calculations
[Add parts of EV cost calculations here]