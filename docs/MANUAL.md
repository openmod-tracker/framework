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
