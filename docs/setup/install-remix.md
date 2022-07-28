---
title: Installing REMix
lang: en-US
---

# Installing REMix

In this section you will learn how to set up your local machine to create and
run REMix models. The workflow provided here assumes, that you have

* a recent [GAMS](https://www.gams.com/) installation (version 37 or above) and
* a conda or mamba python installation.

To create and run REMix models after the installation, you will need to set up
a project folders for every model. We provide numerous
[tutorials and example projects](https://gitlab.com/dlr-ve/remix/projects),
which can be used to gain first experience working with the REMix optimization
framework. Generally, we recommend the following folder structure on your
computer when working with REMix:

```
remix/
├── framework/
│   ├── ...
│   └── ...
└── projects/
    ├── project_1/
    |   └── ...
    └── project_2/
        └── ...
```

## Semi-Automatic installation

You can use the `setup_remix.sh` shellscript provided in the
[gitlab repository](https://gitlab.com/dlr-ve/remix/framework/-/tree/main/install),
which automatically

* sets up a Python environment (`remix-env`),
* installs REMix to that environment and
* connects your GAMS installation to it.

To make use of this script, first create a new directory, e.g. `remix`, on your
machine and copy `setup_remix.sh` to that folder. Next, modify the following
variables at the very top of the script to match your system's specifications:

* `gamsver` , e.g. 37 or 38
* path to the conda or mamba python installation by adjusting the example path.

Finally, you can run the installation script with a terminal (linux) or a git
bash (windows). The installation might take a couple of minutes.

```bash
bash setup_remix.sh
```

In case something went wrong, please have a look at the list of frequent issues
below:

TODO

## Run a REMix model

As suggested in the introduction, we recommend creating a directory for your
projects (e.g. `projects`). You can run the
[tutorials and example projects](https://gitlab.com/dlr-ve/remix/projects)
mentionend above by opening a Terminal or git bash in that folder and cloning
the repository:

```bash
git clone https://gitlab.com/dlr-ve/remix/projects
```

To run any of the examples, change into the REMix directory

```bash
cd ../framework
gams run_remix.gms --datadir=../projects/example-project-1/ --scendir=data
```

The [tutorials section](../tutorials/tutorials-overview.md) of the online
documentation provides further step-by-step guides on how to set up and run a
REMix model.

# Update REMix to the latest version

Open a terminal or git bash in the `framework` pull the latest changes:

```bash
git pull -r
```

# Use the developer version of REMix

Checkout the desired branch of REMix and pull the latest changes. Branches
available are:

* main: Latest stable release of REMix. API-breaking changes will be announced.
* dev: Development branch, which is mostly stable. API-breaking changes can be
  included into this branch without any prior notice.
* all others: Specific changes to implement single features or fix bugs. These
  branches are typically under active development and are not ensured (see below
  to get the list of branches available).
* specific version: You can checkout a specific version of REMix, e.g. `0.7.0`.

Check out any branch by using

```bash
git checkout name-of-the-branch-or-version
git pull -r
```

and replacing name-of-the-branch-or-version with, for example, `dev`.
