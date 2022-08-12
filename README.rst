# Experimental REMix package

## Install

To install, create a new environment, e.g. with `python=3.9`:

::

    conda create -n envname python=3.9
    pip install -e ./path/to/repo/root

Create the gams-python dependencies and copy them into the new environment:

::

    cd /path/to/gams/apifiles/Python/api_39
    python setup.py install
    cp -r /build/lib/* /path/to/mambaforge/envs/envname/Lib/.

## Run model with command line

To run you REMix model, activate your environment, change directory into the
root of your project and use the `run_remix` command with the respective
arguments (values given are the defaults):

::

    conda activate envname
    cd /path/to/root/of/remix/project/
    run_remix --datadir='./data/' --resultdir='./results/' --scendir='.' --resultfile='remix' --lo=3 --names=0 --postcalc=1 --roundts=1 --keep=0

## Run model from python script

TBA

# REMix

REMix is addressing research questions in the field of energy system analysis. The main focus is on the broad techno-economical assessment of possible future energy system designs and analysis of interactions between technologies. This will allow system analysts to inform policy makers and technology researchers to gain a better understanding of both the system and individual components. Some key features include:

- Long term energy system planning with perfect foresight
- Energy system sectors and beyond such as modelling of energy-water-nexus
- Multi-criteria optimization for ecological and resilience indicators

For the documentation of REMix see https://remix.pages.gitlab.dlr.de/docs/.

1. [How to use](#how-to-use)
2. [Latest publications using REMix](#latest-publications-using-remix)
3. [Contributing to REMix](#contributing-to-remix)
2. [Authors and contributors](#authors-and-contributors)
3. [Acknowledgements](#acknowledgements)

## How to use

To run a REMix model, users need a recent [GAMS](https://www.gams.com/)
installation (version 37 or above).

To install REMix you can download the `setup_remix.sh` shellscript from the
`install` directory of this repository and run it. Please find the extensive
installation instructions in the online documentation:
[https://remix.pages.gitlab.dlr.de/docs/setup/install-remix.html](https://remix.pages.gitlab.dlr.de/docs/setup/install-remix.html)

Additionally a data project is required which contains the parametrization of
the model scope and technologies. We provide
[example projects](https://gitlab.com/dlr-ve/remix/projects), which can be used
to gain first experience with running the REMix optimization model.

## Latest publications using REMix

* [Gils et al., 2021, Interaction of hydrogen infrastructures with other sector coupling options towards a zero-emission energy system in Germany](https://www.sciencedirect.com/science/article/pii/S0960148121011769)
* [Sasanpour et al., 2021, Strategic policy targets and the contribution of hydrogen in a 100% renewable European power system](https://www.sciencedirect.com/science/article/pii/S2352484721004704)

## Contribute to REMix

Contributions are welcome, and they are greatly appreciated! Every little bit
helps, and credit will always be given. To learn how to contribute to REMix we
have included a respective seciton in our
[online documentation](https://remix.pages.gitlab.dlr.de/docs/guides/development-merging.html).

## Authors and contributors


## Acknowlegements

