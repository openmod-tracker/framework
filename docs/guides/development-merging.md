---
title: Starting development and merging back to master
lang: en-US
---

# Starting development

With a little knowledge on GAMS you can quickly start to develop the REMix-MISO model further. 
In order to do so you can use the versioning system of git to create a local copy of the code and start adding modifications.

```bash
# Pull the master branch from remote to get the newest version of the codebase.
git pull

# Create a local branch for testing and implementing changes (the -b indicates a new branch should be created).
git checkout -b <new_branch_name> 

# You can now change the files on your local branch by modifiying them. When you are finished remember to commit your changes.
git commit -m "<commit message>"

# If you want others to have access to your branch or want to check out your branch on a different machine you need to push your local branch to remote. The default name for remote is "origin". 
git push --set-upstream origin feature <new_branch_name>

# If you need to switch back to the master branch this can also be done quickly. Switching between your branch and master is quite helpful for finding out if you get different results from the two branches.
git checkout master
```

# Merging to the main branch

To provide your developments to others and allow them to use and build upon your work you need to merge the changes from your branch to the main branch.
To make sure no accidental changes end up in the main branch this requires a so called merge request where you also get some feedback on the code you created.


Merge requests can only be initiated via the web interface at https://gitlab.dlr.de/miso/miso-plain/-/merge_requests.
When you start a new merge request you will be prompted for several infomation:


In the first step you need to define which branches should be merged. 
The source should be your branch (if it does not show up you still need to push it to remote as described in the section above) and the target should be the main branch currently called master.


In the next step you provide additional information on what your branch does and what changes need to be made:
- For "Title" you should use a meaningful title and start it with "Draft:". This indicates to others that the merge request should not yet be merged and will allow you to check if any merge conflicts would occur.
- For "Description" you should provide a short desciption on what the new code does, what additional input files are needed or what new symbols are added to the gdx. This will help the reviewers to better understand your changes.
- For "Assignee" put at least one of the MISO release managers (currently @rubb_en and @wetz_mn)
- For "Reviewers" put someone who also works with MISO and is familiar with either your or similar topics (e.g. transportation networks)
- "Milestones" and "Labels" are currently not required


After submitting the merge request gitlab will automatically try to temporarily merge the code and run the testcases.
You should get either the information that the code can be merged or that there are merge conflicts.


If you encounter merge conflicts, the best way to handle them is to locally pull your master branch to an up-to-date state, switch to your development branch and merge the master branch onto your develpment branch.

```bash
git checkout master
git pull
git checkout <new_branch_name>
git merge master
```

Now you will get a notification in which files the merge conflicts have occured and have to decide for each conflict which version of the code from either your branch or the master branch is the correct one. 
If you resolved the merg conflict in a file, you need to manually confirm it using the git add command.
After you have resolved all merge conflicts you can commit your code again and push it to remote - your merge request will automatically update itself and ideally show you that it can now be merged.


To verify what changes are applied to the code, it is also quite helpful to check the "changes" tab in your merge request to verify you have only changed files you wanted to change. If your code can be merged and you verified all of your changes, remember to change the title of the merge request and remove the "Draft:" prefix to indicate you want to proceed.


# What happens now

Both the reviewers and release managers will take a look at your code and may comment about specific lines of code or may ask additional questions. 
If you started the merge request, GitLab will automatically keep you informed by mail about any changes.
As soon as the changes have been approved by both the reviewer and the release manager, the release manager will merge the branch to master - now your changes have improved the REMix-MISO model for the future!

Additionally, to make future development, application and understanding of your code better, you should consider writing testcases and a short documentation about options, parameters and how to use them properly. In the future, both testcases and documentation may become mandatory for merge requests.
