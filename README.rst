=====
REMix
=====

REMix is addressing research questions in the field of energy system
analysis. The main focus is on the broad techno-economical assessment of
possible future energy system designs and analysis of interactions
between technologies. This will allow system analysts to inform policy
makers and technology researchers to gain a better understanding of both
the system and individual components. Some key features include:

-  Long term energy system planning with perfect foresight
-  Energy system sectors and beyond such as modelling of energy-water-nexus
-  Multi-criteria optimization for ecological and resilience indicators

For the documentation of REMix see https://remix.pages.gitlab.dlr.de/docs/.

Quickstart
==========
To run a REMix model, users need a recent
`GAMS <https://www.gams.com/>`__ installation (version 37 or above). Make sure
the ``GAMS`` PATH is part of your environment variables. In a fresh python
virtual environment (e.g. using conda) install with

.. code:: bash

    pip install remix.core

connect the ``GAMS`` python API to the environment by

.. code:: bash

    TBA

and run your model

.. code:: bash

   cd /path/to/your/remix/project/
   run_remix --datadir='./data/'

The data path contains the parametrization of your model scope and technologies.
We provide `example projects <https://gitlab.com/dlr-ve/remix/projects>`__,
which can be used to gain first experience with running the REMix optimization
model.

Please find the extensive installation instructions in the online documentation:
https://remix.pages.gitlab.dlr.de/docs/setup/install-remix.html

Latest publications
===================

-  `Gils et al., 2021, Interaction of hydrogen infrastructures with
   other sector coupling options towards a zero-emission energy system
   in
   Germany <https://www.sciencedirect.com/science/article/pii/S0960148121011769>`__
-  `Sasanpour et al., 2021, Strategic policy targets and the
   contribution of hydrogen in a 100% renewable European power
   system <https://www.sciencedirect.com/science/article/pii/S2352484721004704>`__

Contribute to REMix
===================

Contributions are welcome, and they are greatly appreciated! Every
little bit helps, and credit will always be given. To learn how to contribute to
REMix we have included a respective seciton in our
`online documentation
<https://remix.pages.gitlab.dlr.de/docs/guides/development-merging.html>`__

Authors and contributors
========================


Acknowlegements
===============

