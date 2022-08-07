## Contributing to the documentation

Most of the documentation is written as Markdown code. 
For a good guide on the basic syntax of markdown see https://www.markdownguide.org/basic-syntax.

To get a rough idea on which type of documentation to place where, the following table might be helpful:

| Section on GitLab pages (docu type) | Purpose                               | Target group                                           | What / How to document |
| ------------------------------------|---------------------------------------|--------------------------------------------------------|------------------------|
| About (Reference)                   | General information                   | People interested what REMix does and how we apply it  | Summary what REMix is and what can be done with it|
| Getting started                     | How-to set up a REMix instance        | People wanting to start using REMix and become users   | step-by-step guide for installation of REMix |
| Explanations                        | Understanding concrete REMix concepts | Advanced users, developers                             | module descriptions: <ul><li>purpose</li><li>required inputs</li><li>constraints and variables</li><li>what can(not) be changed/configured by the user</li></ul> | 
| Tutorials                           | Learning how to do sth.               | Users that should be introduced to a functionality     | <ul><li>Python scripts with step-by-step instructions on how to prepare the model</li><li>We decide what the docu reader shall know</li></ul> |
| (How-to)-Guides                     | Learning how to do sth.               | Experienced users                                      | <ul><li>Step-by-step instruction which could be the answer on a user's question</li><li>The user decides what he/she wants to know</li></ul> |

### Fixing typos and other smaller mistakes

To modify an existing page, use the *Help us improve this page!* link at the end of the page. This will open up the 
corresponding document in the GitLab site in editing mode. After the changes are commited to the repository, the documentation 
will be rebuilt automatically.


### Adding a new page

To add a new page, add the .md file in the appropriate section (tutorials, guides, etc.) under website/docs/. 
Every .md file needs to include a header section for VuePress to identify the documents to include. 
This includes the title to be displayed as well as the language of the document. 
Each page has to start with a level 1 heading (#).


```yaml
---
title: Installing REMix
lang: en-US
---

# Installing REMix
[...]
```

### Adding pages to navbar and sidebar

To add an existing page to the navbar and/or sidebar you need to edit the config.js file located in *docs/.vuepress/*.

### Building the documentation locally

Instead of having to upload the documentation every time you want to see how your changes would look like in the final page, 
it is handy to test them locally before to save you time and avoid breaking something in the public docu.

```bash
mamba create -n docs  Python=3.9 nodejs=16.14.2 yarn
mamba activate docs
```

Now, if you are not yet in the documentation root directory (which you must git clone before), cd into it to where the yarn.lock file is found. There run:

```bash
cd <REMix-PATH>/remix/
yarn install
yarn vuepress dev docs 
```

After the commands has finished executing, you will get a link (e.g. https://localhost:8080/docs/) you can open in your browser to see a local version of the website. 
Any changes you do to your local files in the cloned folder will immediately appear there after saving.


---

Documentation built with [VuePress](https://vuepress.vuejs.org/) and GitLab Pages.

Learn more about GitLab Pages at https://about.gitlab.com/features/pages and the official
documentation https://docs.gitlab.com/ee/user/project/pages/.

## Technical documentation guide

The inline code documentation of the model is used to parse the technical documentation section. There is various things that have to be taken into account when modifying the code in order for this to work properly.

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

### Table regex Patterns

The way in which we find the tables from the code is using regular expressions, also known as regex. The pattern matching for the tables is rather sensitive, it will always look for the following structure:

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

It is rather specific. But is done intentionally that way in order to have as little redundant information in the code. For example: we are trying to avoud defining the table information twice, this would mean having to watch out for multiple instances of the same data.

The contents of the parameter_x lines will be then parsed and assigned to a table which is going to get the idenfifier table_x.

If you want to implement a new parameter, as long as you follow this pattern the documentation should be parsed accodingly.

### Equations

The equations are being parsed directly from the code as well, these get assigned placeholders equivalent to their definitions, notice the previously mentioned placeholder format, example:

```
* // {Eq_converter_unitsBalance} 
Eq_converter_unitsBalance(nodesModelSel,years,converter_techs,vintage)
    $(converter_usedTech(nodesModelSel,years,converter_techs,vintage)
        or converter_usedTech(nodesModelSel,years-1,converter_techs,vintage))
    ...
```

To get the equations from the code there is a tool provided directly by GAMS named "model2tex. This will turn the equations into latex expressions. To use it you would first need to run the model for it to produce a documentation file. 

```
gams run_remix.gms --datadir=testing/instances/minimal_lp/data docfile=docs/scripts/remix --roundts=1
model2tex.sh docs/scripts/remix -m remix

```
We can't use this outputs directly in markdown so they ha ve to be further processed. This is done during the parsing step. The script will take care of assigning the equations to their respective placeholders in the documentation.

### Metadata

The model has in some places some flags that may at first look confusing. For example:

```
** // SET: accNodes|Source/Accounting nodes|set_accnodes.csv
```

Notice the double asterisk. This won't be parsed as a markdown file but it is necessary to generate metadata related to the input files. IF you want to add a new set input file, it is encouraged that you add a similar pattern for it to be taken into account during validation.
The first field is the name the set would have in a table, the second is a more human friendly title and the third is the name of the csv(dat) file you would find the set on.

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
The parsing of this elements is rather sensitive to the current model structure. So if you are changing some generic structure of the model you better have a good reason. Please do a merge request if this is the case. If it breaks the documentation you can always try to figure out a solution in the parsing script.
