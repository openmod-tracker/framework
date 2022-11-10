---
title: "103: Include a DC transmission network"
lang: en-US
---

# 103: Include a DC transmission network

Building up on our previous achievements, we integrate a simple high-voltage direct current transmission network in this tutorial.

We therefore extend the converter technolgies to not only be installed in one single region, but in all four of our four-region model. Demand, renewable potentials and generation capacities differ from region to region. With the possibility of building a transmission network, the optimizer needs to decide if it is cost-optimal to build more generation capacity in a region to satisfy demand, or if a link to another region is more economic.

In the evaluation part, we visualize the energy flows between our model regions summed up over a year.

```{figure} /img/REMix_tutorial103.svg
:align: center
Figure: Modeling overview for tutorial 103.
```