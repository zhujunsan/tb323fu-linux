---
name: y700-upstream-sync
description: "Maintain the TB323FU Linux fork: mirror upstream/main, review downstream patches and Helper releases, integrate San-flavored, validate CI, and roll out a verified kernel on the owner tablet when requested."
---

# TB323FU / San-flavored maintenance

Read the repository root `AGENTS.md` and, on San-flavored, `docs/UPSTREAM-SYNC.md`. A regular check is an upstream/downstream review, not permission to publish or reboot. A full rollout requires the owner's request for integration and device install/reboot.

## 1. Inventory and mirror

- Resolve the checkout and the actual tablet. Record `git status --short --branch`, staged/unstaged changes, all three remotes, branch SHAs, disk space, `uname -r`, `tb323fu-ctl versions`, kernel state (good/current/pending), installed Helper packages, and recovery situation.
- Never reset, stash, clean, force-push, or stage unrelated uncommitted files. Use a separate clean Git worktree outside Syncthing for integration; keep logs, kernel sources, downloads and build artefacts outside that worktree.
- Fetch upstream, origin and downstream. Ensure both local main and origin/main are ancestors of upstream/main; stop on any divergence. Fast-forward main without checkout if another branch is dirty, publish via authenticated Git, verify all three exact SHAs. An authorized fast-forward API update with the expected old SHA is equivalent if Git credentials are unavailable; never force. Main mirrors upstream, including website and Helper. Do not put San changes in main.
- Review downstream from the locked commit in `custom/manifests/sources.json`; compare changes and original author/license with current upstream. Skip desktop-specific or duplicate patches, document why. Keep old candidate provenance pinned if advancing the downstream review cursor.
- Report current vs latest **released** kernel and Helper separately. If nothing new, do not trigger CI or install.

## 2. Authorized integration

- Work from the exact remote San-flavored tip, merge main preserving both histories, resolve only relevant conflicts. Compare Helper against the common ancestor and retain San-specific behavior/tests (in particular San kernel serial recognition), not private machine state.
- Review Linux base, patch set, config, firmware expectations and boot/initramfs contracts. Test the *complete ordered* upstream and local series on the pinned base with `git am`. Do not silently skip conflicts. For absorbed/superseded fixes, prove equivalent code or reverse apply, record provenance in the lock, remove duplicate from the series; for rebases preserve author and original checksums, store local checksum. Evaluate power, display, storage, networking and boot changes conservatively.
- Update the source lock, release identity and notes; record previous verified build separately from the candidate. When the kernel base changes, inspect build tools and host utilities (e.g. Rust Binder or gen_init_cpio source location), preserve modules/DTB/initramfs checks.
- Run `python3 custom-build/scripts/audit-p0.py`, `python3 -m unittest discover -s custom-build/tests -p 'test_*.py'`, `python3 custom-build/ci/stage-kernel-release.py --check-notes`, `cargo test --locked --manifest-path helper/Cargo.toml --workspace`, packaging regression and relevant platform tests. Use a clean worktree and inspect the exact diff before submitting; do not include diagnostic experiments, device logs, private config, tokens, backup files or generated artifacts.
- Push only the intended San-flavored integration using a non-force fast-forward. Check exact CI head SHA, audit and kernel jobs, release tag, and release source identity. If a check fails, investigate and fix only related code. Never install a failed/unverified release.

## 3. Authorized physical rollout

- Compare installed and latest Helper versions. With dpkg, verify released SHA256SUMS and package architecture, simulate apt install; back up /etc/tb323fu to root-only storage, preserve existing conffiles/settings, select only installed Helper components, and verify daemon/CLI, DT2W and unchanged settings. Do not overwrite custom libcamera/Mesa or other held components incidentally. If custom source changes affect installed binaries or packaged files, build/test the matching package rather than replacing them with upstream.
- Verify exact San release asset hashes, project commit and kernel identity. Record running and last known-good fallback, boot target, power/battery and connectivity. Use `tb323fu-ctl kernel inspect` and the Helper's supported local trial install (see docs/custom-kernel.md); do not manually flash partitions. Confirm staged identity and fallback before reboot.
- Reboot only within the authorized rollout. Reattach and verify the exact new uname, Helper status, kernel trial/confirmation, desktop/login session, RustDesk/Syncthing, network, system errors, device status. Confirm/keep only after smoke checks and a working fallback; roll back if booted but checks fail, or report the recovery limitation if unreachable. Hardware interactions not actually tested (touch, audio, camera, suspend, battery) remain unverified.
- Report main SHA, San SHA, relevant accepted/rejected changes, CI/release links, installed versions and validation/fallback status. Keep the worktree clean; remove only our own completed disposable worktree after reviewing its status. Retain useful test logs in a dedicated maintenance directory, not the synced repository.

## Scheduling

For recurring checks: run inventory and upstream/downstream review, report only meaningful updates or blockers, and stop before integration/publication/install/reboot unless that run is authorized. A separately authorized rollout may resume after CI success using the exact commit/tag. Never restart a device simply because a scheduled check ran.
