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
installation (version 37 or above). Additionally a data project is required which contains the parametrization of the model scope and technologies. We provide an
[example project](https://gitlab.com/dlr-ve/remix/example-project) based on
a dataset generated from ... which can be used to gain first experience with
running the REMix optimization model.

### Installation

We provide an installation script, which automatically sets up a Python
environment, installs REMix and connects your GAMS installation to it. You can
find the script `setup_remix.sh` in the `install` folder of this repository.
Please make sure you have GAMS and conda (or mamba) installed on your machine.

To work with REMix, we recommend the following folder structure:

```
remix/
├── framework/
│   ├── ...
│   └── ...
└── projects/
    ├── example_project_1/
    |   └── ...
    └── example_project_2/
        └── ...
```

Create a new directory `remix` on your machine. Copy the `setup_remix.sh`
into that directory and open it in a text editor. Then, add the path to your
conda installation at the top following the template provided as comment. After
that, run the installation script.

```bash
bash setup_remix.sh
```

For your projects, create a new folder (for example, `projects`) and clone the
example project in that folder:

```bash
cd projects
git clone https://gitlab.com/dlr-ve/remix/example-project
```

To run the example, change into the REMix directory

```bash
cd ../framework
gams run_remix.gms --datadir=../projects/example-project/ --scendir=data
```

### Updating to the latest version of REMix

In the `framework` directory open a terminal and pull the latest changes:

```bash
git pull -r
```

### Using the developer version of REMix

Checkout the desired branch of REMix and pull the latest changes. Branches
available are:

* main: Latest stable release of REMix. API-breaking changes will be announced.
* dev: Development branch, which is mostly stable. API-breaking changes can be
  included into this branch without any prior notice.
* all others: Specific changes to implement single features or fix bugs. These
  branches are typically under active development and are not ensured (see below to get the list of branches available).
* specific version: You can checkout a specific version of REMix, e.g. `0.7.0`.

To do this, for example use

```bash
git checkout dev
git pull -r
```

## Latest publications using REMix

* [Gils et al., 2021, Interaction of hydrogen infrastructures with other sector coupling options towards a zero-emission energy system in Germany](https://www.sciencedirect.com/science/article/pii/S0960148121011769)
* [Sasanpour et al., 2021, Strategic policy targets and the contribution of hydrogen in a 100% renewable European power system](https://www.sciencedirect.com/science/article/pii/S2352484721004704)

## Contribute to REMix

Contributions are welcome, and they are greatly appreciated! Every little bit
helps, and credit will always be given. Please reach out to the developers if
you encounter any issues.

### Feedback and bug reports

If you encounter a bug in the software, we appreciate if you open an
[issue](https://gitlab.com/dlr-ve/remix/framework/-/issues). Please include the
following information:

* Your operating system name and version.
* Your REMix and GAMS version.
* A minimal example showcasing the bug or steps to reproduce the bug.

### Request new features

If you have an idea for a new feature, you can open an issue request as well.
Please

* describe what the feature aims to do and how it should work.
* try to narrow down the feature as much as possible, to make implementation
  easier.

### Improve the documentation

Improving the documentation is a very simple start to contribution. If you spot
any mistakes or typos in the documentation, we invite you to create a merge
request. In order to do that, please fork the repository, upload the changes to
your fork and open a merge request (as described below).

### Collaborating with merge request

General information on [merge requests](https://docs.gitlab.com/ee/user/project/merge_requests/)
are provided in the offical GitLab documentation. To create a merge request on
REMix, first create a fork of the repository in your own account. To clone the
fork and keep it in sync with the REMix repository, we encourage you to follow
below workflow:

```bash
git clone https://gitlab.com/YOUR_GITLAB_USERNAME/framework.git
```

or if you are using ssh:

```bash
git clone git@gitlab.com:YOUR_GITLAB_USERNAME/framework.git
```

In order to stay in sync with the REMix/framework base repository, add the
link as remote to your local copy of REMix. We will call the link `"upstream"`.
Fetch branches available and after that, you can pull changes from a specific
branch of the REMix repository (branch `"dev"` in the example below). Adjust the
link in case you are using `ssh` instead of `https`.

```bash
git remote add upstream https://gitlab.com/dlr-ve/remix/framework.git
git fetch upstream
git pull upstream dev --rebase
```

Use the `--rebase` command to avoid merge commits for every upstream pull. If you
want to make changes to REMix:

* Rebase your local dev branch from the REMix dev branch as described above.
* Checkout a new branch from your local dev branch. The name of the branch
  should start with
  * `fix/` if you want to fix something in the code.
  * `features/` if you want to add a new feature.
  * `docs/` if you want to change documentation.
  For example, `git checkout -b fix/what-does-your-branch-fix`.
* Change, add or remove code and/or documentation.
* Make your changes, commit them and create a MR.
* Check back for answers of the maintainers.

### Software tests

After modification of REMix core components, the new implementations should be
tested. This is to ensure it does not break with existing code and to verify
the implemented features provide results as expected. Your merge request will
automatically be tested, however, you can run the tests on your local machine
as well prior to opening the merge request. To do that, in your python
environment with REMix installed install the `pytest` package and then run

```bash
python -m pytest
```

from the root of the `framework` code.

If you want to add your own tests, you can add them in the testing subdirectory.

## Authors and contributors


## Acknowlegements

