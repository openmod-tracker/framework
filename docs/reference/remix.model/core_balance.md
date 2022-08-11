---
title: Core balance
lang: en-UK
---
 # balance
 The equations in this file describe the commodity balancing in the model. 
 ### Balance commodities
 Balancing of commodities for all model regions, time steps, and years
 
$$
\displaystyle \sum_{p\_conv, v, a |  (  ( \color{black}{conv\_coefficientProfile}_{t, n, y, p\_conv, v, a, c}  \neq  0 )  \wedge \color{black}{conv\_usedTech}_{n, y, p\_conv, v} )} ( \color{black}{conv\_activity}_{t, n, y, p\_conv, v, a} \cdot \color{black}{conv\_coefficientProfile}_{t, n, y, p\_conv, v, a, c} + \color{black}{conv\_unitsOnline}_{t, n, y, p\_conv, v} \cdot \color{black}{conv\_coefficient}_{p\_conv, v, a, c, constant} )  + \displaystyle \sum_{p\_stor, v |  (  ( \color{black}{stor_sizeParam}_{p\_stor, v, c, size}  \neq  0 )  \wedge \color{black}{stor_usedTech}_{n, y, p\_stor, v} )} ( \color{black}{stor_level}_{t-1, n, y, p\_stor, v, c} - \color{black}{stor_level}_{t, n, y, p\_stor, v, c} - \color{black}{storage\_losses}_{t, n, y, p\_stor, v, c} )  + \displaystyle \sum_{l, p_tran, v |  ( \color{black}{tran_usedTech}_{l, y, p_tran, v} \wedge \color{black}{l}_{l} )} (  ( \color{black}{tran_flowAlong}_{t, l, y, p_tran, v}   + \color{black}{tran_flowAgainst}_{t, l, y, p_tran, v}   )  \cdot \color{black}{transport\_coefficient}_{p_tran, v, c, coefficient} )  - \displaystyle \sum_{l, p_tran, v |  ( \color{black}{tran_usedTech}_{l, y, p_tran, v} \wedge \color{black}{l}_{l} )} (  ( \color{black}{tran_flowAlong}_{t, l, y, p_tran, v}   + \color{black}{tran_flowAgainst}_{t, l, y, p_tran, v}   )  \cdot \color{black}{transport\_coefficient}_{p_tran, v, c, coefficient} )  + 0.5 \cdot \displaystyle \sum_{l, p_tran, v |  ( \color{black}{tran_usedTech}_{l, y, p_tran, v} \wedge \color{black}{l}_{l} )} (  ( \color{black}{tran_flowAlong}_{t, l, y, p_tran, v}   + \color{black}{tran_flowAgainst}_{t, l, y, p_tran, v}   )  \cdot  ( \color{black}{transport\_coefPerFlow}_{p_tran, v, c, coefPerFlow} + \displaystyle \sum_{distanceType} ( \color{black}{transport\_coefPerDistance}_{p_tran, v, c, distanceType, coefPerDistance} \cdot \color{black}{transport\_distanceParam}_{l, distanceType, distance} )  )  )  + \displaystyle \sum_{sourcesink\_techs | \color{black}{sourcesink\_enabled}_{n, y, sourcesink\_techs, c}}\color{black}{sourcesink\_flow}_{t, n, y, sourcesink\_techs, c} = 0
$$

$$
\forall{ t_{t}, n, y, c}  ~ | ~\color{black}{balance\_usedBalance}_{n, y, c}
$$

