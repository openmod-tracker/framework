---
title: Gas transmission
lang: en-UK
---

# Gas transport networks

The transport of gas (methane and/or hydrogen) can be modelled similarly to the example for electricity transport described above. There are, however, different kinds of energy needs and losses that occur in gas pipelines compared to power lines. The major difference of gas transport to electricity transport is visualised in the figure below.

<p align="center">  
  <img src="../../img/tutorial-05_gas-compression.png" height="300">
</p>

The **transportCoefficient** describes the losses in gas transport due to leakage per distance of 1000 km. It is given as share of the overall transported gas flow. A transportCoefficient of -0.0001 results in a loss of 1 MWh/h over a distance of 1000 km with a set coefficient of 1 GWh/h of the pipeline.

**specCompPower** is the specific extra demand for either electricity or gas to power the compressor that maintains the pressure level within the pipeline. These are the variable losses in compression. A specCompPower of -0.000014 results in the need of 14 MW_comp/(1GW_ch*1000km) of compression/compaction power.
