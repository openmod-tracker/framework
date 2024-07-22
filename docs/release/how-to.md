# Release workflow

## During development

Every MR updates the **upcoming.md** file in the release folder.

## Make a release

1. Update the version number in the {code}`__init__.py` at the
   {code}`remix.framework`.
2. Update the version number in the {code}`remix.framework.model.run_remix.gms`
   file.
3. Rename the {code}`upcoming.md` file to the version number.
4. Merge branch dev into branch main.
5. Tag the merge commit:
   {code}`git tag -a v{VERSIONNUMBER} -m "REMix v{VERSIONNUMBER}"`
6. Push the tag: {code}`git push origin --tags`
7. Create a release from the `Deploy` menu in gitlab and copy the contents of
   the {code}`{VERSIONNUMBER}.md` file in the release folder into the changelog
   of the release.
8. Copy one of the release files and rename it to {code}`upcoming.md`, and
   remove all contents except the header.
