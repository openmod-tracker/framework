---
title: "Electric Heat Pumps"
lang: en-US
---

# Electric Heat Pumps 


Electric heat pumps convert electricity and ambient heat \(e.g. from the air or ground\) into usable heat \(hot water or steam\) for buildings, district heating networks and/or industry by means of a refrigeration cycle and thus with an coefficient of performance \(COP\) of usually higher than one. In REMix, it is represented by the converter module using electricy as input commodity and heat of a certain temperature as output commodity.  

The boilers are generally characterized by their COP and and costs. The latter include specific investment costs as well as fixed and variable operational costs. The COP links the power input to the produced heat. As for all technologies, the boiler capacities may include either or both exogenous and endogenous share. The overall capacity, possibly reduced by a constant or time-variable availability and divided by the corresponding COP defines the possible heat output in each time step. 

Heat pump COPs are strongly depending on the temperature difference ∆ϑ between heat source and heat sink. Given the considerable seasonal variations in ambient temperature, this is particularly important in the case of air source heat pumps. For this reason, the optional
consideration of a heat source temperature profile has been implemented into the model. If a heat source temperature profile is provided, hourly values of heat pump coefficients of performance \(COP\) εHP are calculated using 

∆ϑ\(t\) = ϑinletHP K \−ϑsource N \(t\) 

ε HP \(t\) = 	a1 \· exp \(a2 \· ∆ϑ\(t\)\)  	for ∆ϑ \≥ 20K
			ε HP,max       			for ∆ϑ \< 20K

taking into account the hourly average heat source temperature in each model node ϑsource\(t\), as well as the average inlet temperature ϑinletHP of the corresponding heat application. For all temperature differences ∆ϑ below a minimum value, a constant maximum efficiency is applied, which for higher temperature differences decreases exponentially determined by the constants a1 and a2. Alternatively, a constant COP \(εHP\(t\) = εHP,max∀t\) can be applied to HP technologies relying on heat sources featuring only minor fluctuations in temperature. 

>Is the concept of heat groups and Cap2Peak values still of relevance and should be explained?

##Indicators

Typical model outputs related to electric heat pumps are endogenously added capacities, annual and hourly heat production as well as the corresponding power demand and costs. 
