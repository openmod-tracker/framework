# Release workflow

## During development

Every MR updates the **upcoming.md** file in the release folder.

## Make a release

1. Update the version number in the `__init__.py` of `remix.framework`.
2. Update the version number in the `remix/framework/model/run_remix.gms` file.
3. Rename the `upcoming.md` file to the new version number, e.g. `0.11.0.md`.
4. Merge branch dev into branch main.
5. Tag the merge commit:
  `git tag -a v{VERSIONNUMBER} -m "REMix v{VERSIONNUMBER}"`
6. Push the tag: `git push origin --tags`
7. Create a release from the `Deploy` menu in GitLab and copy the contents of
   the `{VERSIONNUMBER}.md` file in the release folder into the changelog
   of the release.
8. Copy one of the release files and rename it to `upcoming.md`, and remove all
   contents except the header.
