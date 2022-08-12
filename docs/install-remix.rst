.. _installation_label:

Installing REMix
================

In this section you will learn how to set up your local machine to
create and run REMix models. The workflow provided here assumes, that
you have

- a recent `GAMS <https://www.gams.com/>`__ installation (version 37 or
  above) and
- a python installation, for example conda or mamba.

Please make sure,
`GAMS <https://www.gams.com/latest/docs/UG_MAIN.html#UG_INSTALL>`__
is in your PATH in the environment variables. The following steps are shown
with conda as example, but should work analogously with other pyhton
environment managers like ``virtualenv`` or ``mamba``

.. code:: bash

    conda create -n remix-env python=3.9
    conda activate remix-env
    pip install remix.core

After this, you need to link the ``GAMS`` Python apifiles to the environment
your just created, since these are not distributed as a PyPI or conda
package and only come with your ``GAMS`` installation. In oder to do
this, locate your ``GAMS`` installation and copy the apifiles to
your environment:

.. code:: bash

    python setup.py install /path/to/GAMS/38/apifiles/Python/api_39
    cp -r /path/to/GAMS/38/apifiles/Python/api_39/build/lib/* /path/to/conda/envs/remix-env/Lib/.

To check whether your installation was successful, you can type

.. code:: bash

    remix check-installation

In case something went wrong, please have a look at the list of frequent
issues below or open an issue on
`our gitlab <https://gitlab.com/remix/framework/issues>`__.

FAQ: TODO

Run a REMix model
-----------------

To create and run REMix models after the installation, you will need to
set up a project folders for every model. We provide numerous `tutorials
and example projects <https://gitlab.com/dlr-ve/remix/projects>`__,
which can be used to gain first experience working with the REMix
optimization framework. The organization of your projects on your machine
should look like so:

.. code:: bash

    project/
    ├── data/
    |   ├── scen1/
    |   |   ├── subscen1/
    |   |   |   └── ...
    |   |   └── *.dat
    |   ├── scen2/
    |   └── *.dat
    └── ...

To learn more about the structure and inheritance logic please check out the
:ref:`NAMEOFSECTION <NAMEOFSECTION_label>`.

You can run the
`tutorials and example projects <https://gitlab.com/dlr-ve/remix/projects>`__
mentionend above by opening a Terminal or git bash and cloning the repository:

.. code:: bash

    git clone https://gitlab.com/dlr-ve/remix/projects

To run any of the examples, you can change the directory into the
prject folder and use the ``remix run`` command.

.. code:: bash

    cd ../project
    remix run --datadir=./data/

The `tutorials section <../tutorials/tutorials-overview.md>`__ of the
online documentation provides further step-by-step guides on how to set
up and run a REMix model.

Update REMix to the latest version
----------------------------------

In your environment run

.. code:: bash

    pip install remix.core --upgrade

We list notable changes in the API on the :ref:`changelog <changelog_label>`.

Use the developer version of REMix
----------------------------------

Checkout the desired branch of REMix and pull the latest changes.
Branches available are:

- main: Latest stable release of REMix. API-breaking changes will be
  announced.
- dev: Development branch, which is mostly stable. API-breaking changes
  can be included into this branch without any prior notice.
- all others: Specific changes to implement single features or fix bugs.
  These branches are typically under active development and are
  not ensured (see below to get the list of branches available).

- specific version: You can checkout a specific version of REMix, e.g. ``0.7.0``.

Check out any branch by using

.. code:: bash

    git checkout name-of-the-branch-or-version
    git pull -r

and replacing ``name-of-the-branch-or-version`` with, for example, ``dev``.
