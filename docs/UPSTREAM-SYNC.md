# Upstream synchronization

Routine sync ends when local `main` and `origin/main` mirror `upstream/main`.
This includes logo and helper updates. Decide separately whether to bring
them into `san-flavored`.
Do not create a candidate branch or a review PR for ordinary upstream syncs.

1. Fetch upstream, origin and downstream. Preserve staged and unstaged work.
   Check that both main tips are ancestors of upstream/main. Fast-forward
   local main, run `git push origin main:main` and verify both remote tips
   against local main. Stop on divergence. Never force-push the mirror.
2. Review downstream/main since the pin in `custom/manifests/sources.json`.
   Recommend individual fixes for San after checking for upstream equivalents.
   Keep downstream changes off main. Stop here unless San integration is requested.

## When integrating into san-flavored

1. Compare helper with the merge base to identify San changes. Retain applicable
   customizations and tests, including San kernel serial detection.
2. Merge main into an up-to-date san-flavored, preserving both histories.
3. Compare kernel base, patch additions/deletions/content, config, initramfs and
   helper contracts. Update sources.json only after reviewing those changes.
4. Check custom patches for conflicts and absorbed fixes. Remove absorbed
   patches explicitly with provenance; never silently skip failures.
5. Update [release notes](../custom/release-notes.json) with the version's
   changes, known limitations and device validation. The workflow fills in
   source and build details using the [template](../custom-build/ci/kernel-release-notes.md).
6. Run applicable local checks, commit the synchronization and source-lock
   changes, and push san-flavored. After the audit and build succeed, CI uploads
   verified assets and publishes the release on GitHub.

CI covers source audit, helper workspace tests, packaging regression and an
san-flavored build on san-flavored pushes. Baseline rebuilding is opt-in
for explicit investigations, not a gate for routine builds. Record the last green
source revision so that pending updates are not mistaken for validated builds.
The project [maintenance Skill](../.agents/skills/y700-upstream-sync/SKILL.md)
defines scheduled read-only checks and explicitly authorized rollout steps.
Device validation is tracked separately and recorded in the release notes.

## Device rollout

Report both kernel and Helper release versions against the running tablet.
For a requested full rollout, update Helper through its installed package
manager and preserve local settings. Wait for the San workflow and release
for the exact pushed commit. Verify the published checksums and kernel
identity before installing the San image through Helper with a known-good
fallback. Distinguish a staged update from a confirmed boot. Check the
running release and confirmation status after reboot.
