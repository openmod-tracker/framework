# Contributing to the documentation

If you want to contribute to the documentation, you need to install the docs
dependencies first. You can do so by running

```bash
pip install -e .[docs]
```

in the `remix/framework` directory and in your local REMix environment.

Most of the documentation is written as Markdown code.
For a good guide on the basic syntax of Markdown see [https://www.markdownguide.org/basic-syntax](https://www.markdownguide.org/basic-syntax).

## General overview

To get a rough idea on which type of documentation to place where, the following table might be helpful:

| Section on GitLab pages (docu type) | Purpose                                          | Target group                                          | What / How to document                                                                                                                                           |
| ----------------------------------- | ------------------------------------------------ | ----------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Introduction                        | Concept and feature overview information         | People interested what REMix does and how we apply it | Summary what REMix is and what can be done with it                                                                                                               |
| Tutorials and example applications  | Installing REMix and learning how to run a model | Users that should be introduced to a functionality    | <ul><li>Python scripts with step-by-step instructions on how to prepare the model</li><li>We decide what the docu reader shall know</li></ul>                    |
| Explanations                        | Understanding concrete REMix concepts            | Advanced users, developers                            | module descriptions: <ul><li>purpose</li><li>required inputs</li><li>constraints and variables</li><li>what can(not) be changed/configured by the user</li></ul> |
| Developing REMix                    | Contributing to REMix development                | Experienced users                                     | <ul><li>Contribution guidelines</li><li>list of contributors</li><li>changelog</li><li>releases</li><ul>                                                         |
| Guides                              | Learning how to do sth.                          | Experienced users                                     | <ul><li>Step-by-step instruction which could be the answer on a user's question</li><li>The user decides what s/he wants to know</li></ul>                     |

## Fixing typos and other smaller mistakes

If you find mistakes are typos in the documentation, you are invited to fix them if you like. To do so, you can
simply click the "Edit this page" button and follow along. After the changes are committed to the repository and
approved, the documentation will be rebuilt automatically.


## Generating new content

When wanting to generate new content for the documentation and not just fix existing one, it might be easier to
create a merge request from a GitLab issue. If you are creating a new branch, make sure to prefix its name with
`pages/`, so that it will automatically be built and appear in the drop-down menu in the top right corner of the
documentation page. For a general introduction on how to contribute to REMix, head to
{ref}`this section <contributing_active_dev_label>`.


## Adding a new page

To add a new page, add the .md file in the appropriate section (tutorials,
guides, etc.) in the `/docs/` directory and include it in the table of contents.
To include it, simply add the link to the document in one of the tocs of
the `contents.rst` file or any of the files included in the subsections (e.g.
`tutorials/advanced.md`).

Every .md file needs to include a header section. This includes the title to be
displayed as well as the language of the document. Each page has to start with
a level 1 heading (#).

```yaml
---
title: Installing REMix
lang: en-US
---
# Installing REMix
[...]
```

## Building the documentation locally

Instead of having to upload the documentation every time you want to see how your changes would look like in the final page, it is handy to test them
locally before to save you time and avoid breaking something in the public docu.
To do so, just run

```bash
sphinx-autobuild docs public
```

in the documentation root directory (typically `remix/framework`).

After the command has finished executing, you will get a link
(e.g. http://127.0.0.1:8000) which you can open in your browser to see a local
version of the website. Any changes you do to your local files in the cloned
folder will immediately appear there after saving.

N.B.: The changelog is built automatically in the CI pipeline in GitLab, so will not appear in your local build. This is not a bug.

[//]: # (On https://gitlab.dlr.de/remix/framework/-/merge_requests/166, there is a description on how to build it locally anyway.)

## Checking if links work

Sphinx offers the option to check for broken links. You can build the docs and
check for links using the following command:

```
sphinx-build -b linkcheck docs public
```

## Creating figures in the REMix design

If you happen to need a figure to better explain whatever concept you want to
describe in the documentation, there is a figure template you can build on:
{download}`REMix_figures_template_guidelines.svg </img/REMix_figures_template_guidelines.svg>`

---

The documentation is built with [Sphinx](https://www.sphinx-doc.org/) and
the [PyData Sphinx theme](https://github.com/pydata/pydata-sphinx-theme).

## Referencing within docs

It is possible to define link anchors with

```(link_anchor_label)=```

and reference to these link anchors using

``` {ref}`Text for link <link_anchor_label>` ```

This has the advantage that independent where the document lies we want to
reference to, we can simply insert the link anchor label. The links do not break on
changes in the directory structure. Also, the links can be inserted in the middle
of each document, so if you want to specifically reference a sbsection, table,
figure or equation, you can do that.

To reference sections in the GAMS code documentation (`remix.framework.model` code)
there are default anchors for every page following this structure:

``` {ref}`Text for link <remix_model_{FEATURE}_label>` ``` where `{FEATURE}` has
to be replaced with `core_transport`, `core_sets`, etc. If you want to include
new labels for subsections of the documentation, you have to create a new label
inside the docstrings of the GAMS code.

To reference sections in the Python code, a similar syntax can be used, but
instead of `{ref}` at the beginning, you need to use `{func}`, `{class}`, `{meth}`
for Python functions, classes or methods respectively depending on what you actually
want to reference. A functioning cross reference to a `run_remix` function would be
written as follows, for example:

``` {func}`remix.framework.api.run.run_remix` ```

More information about this is available in the
[Sphinx documentation](https://www.sphinx-doc.org/en/master/usage/restructuredtext/domains.html#cross-referencing-python-objects).

## Technical documentation guide

The inline code documentation of the model is used to parse the technical documentation section. There are various things that have to be taken into account when modifying the code in order for this to work properly.

### Markdown in code

Most of the functionality of the documentation comes from having markdown snippets in the source code. Everything written after the following pattern will be considered markdown code:

```
* //
```

Inside these markdown snippets one can include {identifier} placeholders which can be used during the parsing to insert tables or equations. Example:

```
* // ### converter_capacityParam
* // Capacity parameters describe the expansion boundary conditions.
* // {table_converter_capacityParam}
```

Here, the table_converter_capacityParam placeholder will be replaced with the table with that identifier. In the following section we explain how to assign objects to the identifiers. First we will explain the tables.

### Table regex patterns

The way in which we find the tables from the code is using `regular expressions`, also known as `regex`. The pattern matching for the tables is rather sensitive, it will always look for the following structure:

```
* // {table_x}
set pc_x
    /
    parameter_1          "Title|Description|constraint_a:value;constraint_b:[fields]"
    parameter_2          "Title|Description|"
    /;
table ...
... ;
```

It is rather specific, but done intentionally that way in order to have as little redundant information in the code as possible. For example: we are trying to avoid defining the table information twice, this would mean having to watch out for multiple instances of the same data.

The contents of the parameter_x lines will be then parsed and assigned to a table which is going to get the identifier table_x.

If you want to implement a new parameter, as long as you follow this pattern the documentation should be parsed correctly.

### Equations

The equations are being parsed directly from the code as well, these get assigned placeholders equivalent to their definitions. Notice the previously mentioned placeholder format, example:

```
* // {Eq_converter_unitsBalance}
Eq_converter_unitsBalance(nodesModelSel,years,converter_techs,vintage)
    $(converter_usedTech(nodesModelSel,years,converter_techs,vintage)
        or converter_usedTech(nodesModelSel,years-1,converter_techs,vintage))
    ...
```

To get the equations from the code there is a tool provided directly by GAMS named "model2tex". This will turn the equations into LaTeX expressions. To use it you would first need to run the model for it to produce a documentation file.

```
remix run --datadir=testing/instances/minimal_lp/data --docfile=docs/scripts/remix --roundts=1
model2tex.sh docs/scripts/remix -m remix
```

We can't use these outputs directly in markdown so they have to be further processed. This is done during the parsing step. The script will take care of assigning the equations to their respective placeholders in the documentation.

```
python ./docs/scripts/parse_model_markdown.py
```

### Metadata

The model has in some places some flags that may at first look confusing. For example:

```
** // SET: accNodes|Source/Accounting nodes|set_accnodes.csv
```

Notice the double asterisk. This won't be parsed as a markdown file but it is necessary to generate metadata related to the input files. If you want to add a new set input file, it is encouraged that you add a similar pattern for it to be taken into account during validation.
The first field is the name the set would have in a table, the second is a more human-friendly title and the third is the name of the csv(dat) file you would find the set on.

There is also some other examples of metadata strings to be highlighted. i.e.

```
** // SAME: accLinksData|linksData
```

The SAME flag will assign the first element to the second one at the time of validating the input data.

```
** // MAP: nodesData|accNodes|map_accnodes.csv
```

The MAP flag will construct a mapping between the first and the second set and assign it to the given csv(dat) file name.

```
** // UNION: accNodesData|Accounting and data nodes|set_accnodesdata.csv
```

The UNION flag is assigned to the union of one or more input sets. It won't actually generate a union but it is important that you declare it if you are using this kind of construction.

### Notes on regex

The parsing of these elements is rather sensitive to the current model structure. So if you are changing some generic structure of the model you better have a good reason. Please do a merge request if this is the case. If it breaks the documentation you can always try to figure out a solution in the parsing script.
