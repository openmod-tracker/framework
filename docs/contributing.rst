.. _contributing_label:

Contribute to REMix
===================

Contributions are welcome, and they are greatly appreciated! Every
little bit helps, and credit will always be given. Please reach out to
the developers if you encounter any issues.

Feedback and bug reports
------------------------

If you encounter a bug in the software, we appreciate if you open an
`issue <https://gitlab.com/dlr-ve/remix/framework/-/issues>`__. Please
include the following information:

-  Your operating system name and version.
-  Your REMix and GAMS version.
-  A minimal example showcasing the bug or steps to reproduce the bug.

Request new features
--------------------

If you have an idea for a new feature, you can open an issue request as
well. Please

-  describe what the feature aims to do and how it should work.
-  try to narrow down the feature as much as possible, to make
   implementation easier.

Actively develop REMix
----------------------

You can easily participate in the active development of REMix, for
example by providing your developments to others and allow them to use
and build upon your work. For this, you need to merge the changes you
made into the framework. To make sure no accidental changes are made
this requires a so called merge request where you also get some feedback
on the code you created. There are three different entry points for your
active development:

-  documentation.
-  pre- and postprocessing.
-  REMix core.

We will walk you through changing your REMix set up to make active
development possible and give an overview on the entry points mentioned.

Workflow for active development
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

We use ``git`` as software versioning tool to maintain and develop
REMix. You can make changes to the source code on your local copy of the
software and create a merge request to include your changes in the
official software. Information on `merge
requests <https://docs.gitlab.com/ee/user/project/merge_requests/>`__
are provided in the offical GitLab documentation.

Before creating a merge request on REMix you have to

1. create a fork of the repository in your own account and
2. delete the ``framework`` folder containing the REMix installation
   from your machine. Note, you do NOT need to reinstall REMix after
   this process.

After this, open a terminal or git bash in the ``remix`` folder (the
folder where your ``framework`` installation used to be) and clone your
fork:

.. code:: bash

   git clone https://gitlab.com/YOUR_GITLAB_USERNAME/framework.git

or if you are using ssh:

.. code:: bash

   git clone git@gitlab.com:YOUR_GITLAB_USERNAME/framework.git

This creates a new folder ``framework`` and downloads the contents from
your fork of the source code. Then install REMix develop and/or documentation
requirements:

.. code:: bash

   cd framework
   mamba activate remix-env
   pip install -e .[dev]
   pip install -e .[docs]

In order to stay in sync with the original ``remix/framework`` repository, we
add a link as remote to your local copy of REMix. We will call the link
``"upstream"``. Fetch branches available and after that, you can pull changes
from a specific branch of the REMix repository (branch ``"dev"`` in the example
below). Adjust the link in case you are using ``ssh`` instead of ``https``.

.. code:: bash

   git remote add upstream https://gitlab.com/dlr-ve/remix/framework.git
   git fetch upstream
   # checkout your local dev branch and pull updates to from the dev branch of
   # the upstream repository (remix/framework) and rebase
   git checkout dev
   git pull upstream dev --rebase

We use the ``--rebase`` command to avoid merge commits for every
upstream pull. If you want to make changes to REMix, you can now follow
these steps:

-  Rebase your local ``dev`` branch from the REMix ``dev`` branch as
   described above.
-  Checkout a new branch from your local ``dev`` branch. The name of the
   branch should start with

   -  ``fix/`` if you want to fix something in the code.
   -  ``features/`` if you want to add a new feature.
   -  ``docs/`` if you want to change documentation. For example,
      ``git checkout -b fix/what-does-your-branch-fix``.

-  Change, add or remove code and/or documentation.
-  Make your changes and commit them.
-  Push your changes to your fork of the repository.
-  Open a new `merge
   request <https://gitlab.dlr.de/remix/framework/-/merge_requests>`__.
-  Check back for answers of the maintainers.

Merge request workflow
~~~~~~~~~~~~~~~~~~~~~~

When you start a new merge request, you will be prompted for several
information:

1. Define which branch of your fork should be merged into which branch
   of the framework.
2. Provide the information required by GitLab:

   -  Give a meaningful ``Title`` to the merge request, which briefly
      summarizes the changes applied. If it is still work in progress,
      you can mark it a draft by adding ``Draft:`` as prefix for the
      title.
   -  In the ``Description`` you should provide a short description on
      what the new code does, what additional input files are needed or
      what new symbols are added to the gdx. This will help the
      reviewers to better understand your changes.
   -  For ``Assignee`` put at least one of the REMix release managers
      (currently @rubb_en and @wetz_mn).
   -  For ``Reviewers`` put someone who also works with REMix and is
      familiar with either your or similar topics (e.g. transportation
      networks).
   -  ``Milestones`` and ``Labels`` are currently not required.

3. After submitting the merge request GitLab will automatically try to
   temporarily merge the code and run the testcases. You should get
   either the information that the code can be merged or that there are
   merge conflicts.
4. If your code can be merged and you verified all of your changes,
   remember to change the title of the merge request and remove the
   ``Draft:`` prefix to indicate you want to proceed.
5. Reviewers and release managers will take a look at your code and may
   comment about specific lines of code or may ask additional questions.
   If you started the merge request, GitLab will automatically keep you
   informed by mail about any changes.
6. As soon as the changes have been approved by both the reviewer and
   the release manager, the release manager will merge the branch to
   main - now your changes have improved the REMix model for the future!

.. note::

    **Tips on resolving merge conflicts**

    If you encounter merge conflicts, the best way to handle them is to
    locally pull your main branch to an up-to-date state, switch to your
    development branch and merge the main branch onto your development
    branch.

    .. code:: bash

      git checkout main
      git pull -r upstream main
      git checkout <new_branch_name>
      git merge --no-ff main

    Now you will get a notification in which files the merge conflicts have
    occured and have to decide for each conflict which version of the code
    from either your branch or the main branch is the correct one. If you
    resolved the merge conflict in a file, you need to manually confirm it
    using the ``git add`` command. After you have resolved all merge
    conflicts you can commit your code again and push it to remote - your
    merge request will automatically update itself and ideally show you that
    it can now be merged.

    To verify what changes are applied to the code, it is also quite helpful
    to check the ``"changes"`` tab in your merge request to verify you have
    only changed files you wanted to change.

    **Where to find what code in REMix framework**

    After getting to know how to collaborate, we will quickly show where you
    can make changes in REMix. The graph below gives you an overview of the
    repository structure:

    .. code:: bash

        framework/
        ├── docs/
        ├── remix/framework/
        └── testing/

--------------

Improve the documentation
~~~~~~~~~~~~~~~~~~~~~~~~~

Improving the documentation is a very low level entry point to contribution. If
you spot any mistakes or typos in the documentation, we invite you to create a
merge request. In order to do that, follow the steps listed above. The online
documentation can be found in the ``docs`` subdirectory of ``framework``. More
information about the documentation contribution can be

Implement pre- or postprocessing tools (Python)
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

The pre- and postprocessing of any model instance is done using Python.
In the framework folder structure, you will find the ``pytools/``
subdirectory which contains all Python code required for pre- and
postprocessing the model instance and to start an optimization run.

Implement new core features or fix bugs (GAMS)
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

The core of REMix is written in GAMS and can be found in the same place
as the Python code (source subdirectory).

Software tests
--------------

Lastly, to ensure changes made in the code do not break with existing
code and to verify the implemented features provide results as expected,
automatic software tests are carried out. This helps to make future
development, application and understanding of the code better. If you
make changes to REMix core components or in the pre- and postprocessing,
we encourage you to write testcases and a short documentation about
options, parameters and how to use them properly.

A merge request will automatically run these tests. However, you can run
the tests on your local machine as well prior to opening the merge
request. To do that, in your Python environment with REMix installed
install the ``pytest`` package and then run

.. code:: bash

    python -m pytest

from the root of the ``framework`` code.

If you want to add your own tests, you can add them in the testing subdirectory.
In case you have any questions on setting up specific tests, do not hesitate to
reach out to the developers.
