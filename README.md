# REMix

REMix is addressing research questions in the field of energy system analysis.
The main focus is on the broad techno-economical assessment of possible future
energy system designs and analysis of interactions between technologies. This
will allow system analysts to inform policy makers and technology researchers
to gain a better understanding of both the system and individual components.
Some key features include:

- Long-term energy system planning with perfect foresight
- Energy system sectors and beyond such as modeling of energy-water nexus
- Multi-criteria optimization for ecological and resilience indicators

The documentation of REMix ist hosted online on https://remix.pages.gitlab.dlr.de/framework/.

## How to use

To run a REMix model, users need a recent [GAMS](https://www.gams.com/)
installation (version 37 or above).

To install REMix, clone this repository, create a new Python environment and install it through pip:

```bash
git clone https://gitlab.dlr.de/remix/framework.git
```

```bash
cd framework
conda create -n remix-env python
conda activate remix-env
pip install -e .[dev]
```

Please find the extensive installation instructions in the online documentation:
[https://remix.pages.gitlab.dlr.de/docs/setup/install-remix.html](https://remix.pages.gitlab.dlr.de/docs/install-remix.html)

Additionally, a data project is required which contains the parametrization of
the model scope and technologies. We provide
[example projects](https://gitlab.com/dlr-ve/remix/projects), which can be used
to gain first experience with running the REMix optimization model.

To run your model, you can use the command line interface:

```bash
conda activate remix-env
remix run --datadir=/path/to/data/folder/of/your/model/data
```

All configuration options available with the command line tool are documented
in the online documentation.

## Latest publications using REMix

* [Gils et al. (2021): "Interaction of hydrogen infrastructures with other sector coupling options towards a zero-emission energy system in Germany"](https://www.sciencedirect.com/science/article/pii/S0960148121011769)
* [Sasanpour et al. (2021): "Strategic policy targets and the contribution of hydrogen in a 100% renewable European power system"](https://www.sciencedirect.com/science/article/pii/S2352484721004704)

## Contribute to REMix

Contributions are welcome, and they are greatly appreciated! Every little bit
helps, and credit will always be given. To learn how to contribute to REMix we
have included a respective section in our
[online documentation](https://remix.pages.gitlab.dlr.de/framework/dev/contributing.html).

## Authors and contributors

Authors: https://remix.pages.gitlab.dlr.de/framework/dev/authors.html

Contributors: https://remix.pages.gitlab.dlr.de/framework/dev/contributing.html

## Acknowledgments

The development of REMix has been financed through a lot of projects over the years. These are:

...
