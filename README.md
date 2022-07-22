# REMix

REMix is addressing research questions in the field of energy system analysis. The main focus is on the broad techno-economical assessment of possible future energy system designs and analysis of interactions between technologies. This will allow system analysts to inform policy makers and technology researchers to gain a better understanding of both the system and individual components. Some key features include:

- Long term energy system planning with perfect foresight
- Energy system sectors and beyond such as modelling of energy-water-nexus
- Multi-criteria optimization for ecological and resilience indicators

For the documentation of REMix see https://remix.pages.gitlab.dlr.de/docs/

1. [How to use](#how-to-use)
2. [Latest publications using REMix](#latest-publications-using-remix)
3. [Contributing to REMix](#contributing-to-remix)
2. [Authors and contributors](#authors-and-contributors)
3. [Acknowledgements](#acknowledgements)


## How to use

To run a REMix model users need a recent [GAMS](https://www.gams.com/) installation. Additionally a data project is required which contains the parametrization of the model scope and technologies. We provide an [example project](https://gitlab.com/dlr-ve/esy/remix/example-project) based on a dataset generated from ... which can be used to gain first experience with running the REMix optimization model.

```bash
git clone https://gitlab.com/dlr-ve/esy/remix/remix
git clone https://gitlab.com/dlr-ve/esy/remix/example-project

cd remix
gams run_remix.gms --datadir=../example-project/ --scendir=data
```

## Latest publications using REMix

* [Gils et al., 2021, Interaction of hydrogen infrastructures with other sector coupling options towards a zero-emission energy system in Germany](https://www.sciencedirect.com/science/article/pii/S0960148121011769)
* [Sasanpour et al., 2021, Strategic policy targets and the contribution of hydrogen in a 100% renewable European power system](https://www.sciencedirect.com/science/article/pii/S2352484721004704)

## Your contribution to REMix

Contributions are welcome, and they are greatly appreciated! Every little bit
helps, and credit will always be given.

### Feedback and bug reports

If you encounter a bug in the software, we appreciate if you open an
[issue](https://gitlab.com/dlr-ve/framework/-/issues). Please include to
following information:

* Your operating system name and version.
* Your REMix and GAMS version.
* A minimal example showcasing the bug or steps to reproduce the bug.

### Request new features

If you have an idea for a new feature, you can open an issue request as well.
Please

* Describe what the feature aims to do and how it should work.
* Try to narrow down the feature as much as possible, to make implementation
  easier.

### Improve the documentation

Improving the documentation is a very simple start to contribution. If you spot
any mistakes or typos in the documentation we invite you to create a merge
request. In order to do that, please fork the repository and upload the
changes to your fork (as described below).

### Collaborating with merge request

General information on [merge requests](https://docs.gitlab.com/ee/user/project/merge_requests/)
are provided in the offical gitlab documentation. To create a merge request on
REMix, you should

To create a merge request on REMix/framework, first create a fork of the
repository in your own account. To clone the fork and keep it in sync with the
REMix repository, you should follow this workflow:

```bash
git clone https://gitlab.com/YOUR_GITLAB_USERNAME/framework.git
```

or if you are using ssh:

```bash
git clone git@gitlab.com:YOUR_GITLAB_USERNAME/framework.git
```
and then install the dependencies by running

```bash
pip install -e .[dev]
```

from the root of the framework folder in a fresh python environment.

In order to stay in sync with the REMix/framework base repository, add the
link as remote to your local copy of REMix. We will call the link `"upstream"`.
Fetch branches available and after that, you can pull changes from a specific
branch of the REMix repository (branch `"dev"` in the example below). Adjust the
link in case you are using `ssh` instead of `https`.

```bash
git remote add upstream https://gitlab.com/dlr-ve/framework.git
git fetch upstream
git pull upstream dev --rebase
```

Use the `--rebase` comand to avoid merge commits fo every upstream pull. If you
want to make changes to REMix:

* Rebase your local dev branch from the REMix dev branch as described above.
* Checkout a new branch from your local dev branch.
* Change, add or remove code and/or documentation.
* Make your changes, commit them and create a MR.
* Check back for answers of the maintainers.

### Software tests

After modification of REMix core components, the new implementations should be
tested. This is to ensure it does not break with existing code and to verify
the implemented features provide results as expected. Your merge request will
automatically be tested, however, you can run the tests on your local machine
as well. To do that, in your python environment with REMix installed install
the `pytest` module and then run

```bash
python -m pytest
```

If you want to add your own tests, you can add them in the testing subdirectory.
Please reach out to the developers, if you encounter any issues with this.

## Authors and contributors


## Acknowlegements

