# Custom kernel builds

The initial build runs on a native ARM64 Linux host (Ubuntu 24.04), with Clang/
LLVM 18 and GCC for the static initramfs helpers. Linux v7.4 requires Rust
for Binder; the dependency script installs Rust 1.99.1 with rust-src/rustfmt,
bindgen 0.72.1 and libclang 18. The build asserts Rust Binder is enabled. Ubuntu's build-host version
does not determine the device root filesystem version (target: Ubuntu 26.04).
On macOS, use CI first; a Linux ARM64 Docker VM can later run the same scripts.
No local container engine is started by these scripts.

The fast audit job also runs `custom-build/tests/test-initramfs-packaging.sh`
with real squashfs-tools and the upstream initramfs packer. It first reproduces
the inherited `SOURCE_DATE_EPOCH`/explicit-timestamp conflict, then verifies the
adapter creates a cpio with shared modules and preserves the parent epoch.
Synthetic module fixtures are used here; this is not a boot or module-load test.
`custom-build/scripts/build-initramfs.sh` removes `SOURCE_DATE_EPOCH` only from
the packer's subprocess because upstream already fixes squashfs timestamps to
zero. Kernel compilation retains the source-derived timestamp.

```sh
bash custom-build/ci/install-deps.sh
bash custom-build/scripts/build-kernel.sh san-flavored
# Optional: investigate our toolchain against the original upstream tree.
bash custom-build/scripts/build-kernel.sh baseline
# Separate fresh directory per selection. The default builds the complete custom stack.
BUILD_WORK=/absolute/path/gpu-only PATCH_IDS=0620,0621,0622 bash custom-build/scripts/build-kernel.sh san-flavored
BUILD_WORK=/absolute/path/video-only PATCH_IDS=1052 bash custom-build/scripts/build-kernel.sh san-flavored
```

Use a fresh work directory for every attempt. Set `BUILD_WORK` to an absolute
path on a filesystem with at least 28 GiB free. This initial threshold is a
conservative admission check, not a measured upper bound. BTF/DWARF may require
more disk; CI records capacity and logs. Default parallelism follows `nproc`;
CI uses four (`BUILD_JOBS=4`) on the free four-core ARM64 runner.
Do not disable BTF/security or trim the baseline merely to fit a runner.

The build pins the Linux commit and verifies the complete upstream patch file
hash set, applies it with `git am`, and uses upstream config fragments. It builds
Image/the display DTB/modules, installs the external amplifier module, checks every module's
vermagic, constructs shared modules through upstream initramfs/build.sh, then
rebuilds Image with the initramfs. It checks the final ARM64 header, release
banner, embedded display DTB and embedded initramfs.

`out/build-PROFILE/artifacts/` contains Image, Image.gz, display DTB, initramfs,
config, source lock, source commits, package versions, carried patch/module
sources and checksums. Custom CI identities include the independent semantic
version, build run/attempt and compatible upstream tNN suffix; the project
commit is recorded separately. See [CUSTOM-CHANGELOG.md](CUSTOM-CHANGELOG.md).
They remain local-install/testing artifacts, not automatically published releases.
No stock boot image or device firmware is required or
included. Packaging an Android boot image later requires the user's own stock
image and upstream tooling; this job performs no partition writes.

Routine CI builds only san-flavored after the fast checks. The original upstream
baseline already passed our initial toolchain validation; upstream releases can
also be used as control artifacts after recording their source/config versions.
Do not assume the latest release represents current upstream main. Use the local
`baseline` build above for toolchain changes or regression investigations.
The t74 batch retains 25 custom patches; absorbed GPU fixes 1046–1048 and
AV1 patch 1057 are now supplied by the base/upstream series. Double-tap-to-wake is available as an opt-in runtime feature. The y17 initramfs
fsck behavior is not part of this kernel patch stack. The deep system-domain
power-off parameter remains disabled by default. Actual power/throughput impact
is unmeasured. On t74 use `PATCH_IDS=1041,1052` for the remaining parts of the old five-patch
selection, or `PATCH_IDS=1052` for a no-Wi-Fi-patch comparison in a fresh
work directory. Use the old release tree to reproduce its exact historical series.

Every push to `san-flavored` starts CI. A successful audit and kernel build
publish a GitHub release with verified assets and links to the commit and CI run.
Update `custom/release-notes.json` when changing the version or upstream base.
The first release uses `san-v<VERSION>-t<NN>`. A later commit with the same
version and baseline adds `-g<12-character SHA>` to the tag. A rerun for an
already published commit reuses that release. Manual workflow runs build only
unless a release tag is supplied.

## Free-runner performance and storage policy

The first green run took 48m35s for baseline and 51m03s for integration (the
former name of san-flavored), serially.
Both used only two compilation jobs and no compiler cache. Routine builds now
use the standard public-repository `ubuntu-24.04-arm` runner and four compiler jobs
for san-flavored. Only the board's display DTB is
built, not DTBs for unrelated machines. No kernel config/features are trimmed.
Cold-build speedup must be measured in the new run; no fixed duration is promised.

Set `USE_CCACHE=1` to use compiler caching locally. CI keeps a compressed
ccache capped at 2 GiB and checks compiler content for validity.
No unsafe cache-sloppiness settings are used. New CI identities still force the
necessary version/module regeneration and final linking. The first run is cold;
later hits depend on changed sources/config and eviction. Ccache stats are saved
with successful build outputs and printed in the job log even after build failure.
Remote caching is used only if the repository cache cap is at most 10 GiB. It is
never increased by the workflow; older snapshots are evicted by GitHub at the cap.

CI uploads the build outputs in `kernel-artifacts.tar.gz` (which
contains `SHA256SUMS`). Retention is three days, and the already-compressed bundle
is not compressed again by upload-artifact. A 100 MiB bundle cap and 400 MiB
repository artifact soft budget prevent unbounded accumulation. If the cap is
reached or storage usage cannot be checked, the workflow skips the full archive
or upload and explains why in its job summary; no previous artifacts are deleted.
Actions logs remain available. This repository guard cannot account for storage
consumed by other repositories/Packages under the owner's shared account quota.

The workflow refuses non-public repository compute and never selects paid larger
runners. New pushes cancel superseded runs on the same branch. These policies
do not modify account billing settings, spending budgets or cache storage limits.

Reproducibility status: source inputs and compiler major are fixed; package
versions are recorded, but apt repository snapshots, runner image and complete
toolchain hashes are not yet pinned. Byte-for-byte reproducibility is not yet
claimed. Initial build/boot status must be read from CI and device evidence.
