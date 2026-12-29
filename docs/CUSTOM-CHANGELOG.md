# san-flavored kernel versions

## 0.10.0 (2026-12-29)

Merges [kernel-t74](https://github.com/joonhoekim/tb323fu-linux/releases/tag/kernel-t74)
and Helper 0.4.15, with 201 upstream patches on Linux v7.4. Retains 25 San
patches; rebases 00y1, 1043 and 1064, absorbs 1046/1047/1048 and supersedes
1057 with upstream Iris4 patch 0256. See [synchronization review](UPSTREAM-SYNC-2026-12-29.md).
The patch stack and local source, Helper and packaging tests pass; CI build
and tablet validation are pending.

## 0.9.0 (2026-12-23)

[Kernel t72](https://github.com/joonhoekim/tb323fu-linux/releases/tag/kernel-t72)
uses 237 upstream patches on Linux v7.3. All 29 San patches remain in the
series. The MST v10 backport updates dock handling. Patch 0250 disables
periodic CPUCP vote reads by default while retaining San memlat tuning.
Patches 0249, 0251 and 0252 limit rear camera gain and improve lens resume
and settling. Device validation is pending.

## 0.8.0 (2026-12-09)

Updates to [kernel-t71](https://github.com/joonhoekim/tb323fu-linux/releases/tag/kernel-t71)
with 233 upstream patches and 29 custom patches on Linux v7.3. The source also
includes the upstream Open Device Helper switch from `8a9fecb`.

Upstream patches 0247 and 0248 replace the experimental double-tap-to-wake
patches 1070 and 1071. Double-tap-to-wake is off by default. Enable it under
Display in the updated Helper or use `tb323fu-ctl touch tap-to-wake on`.
Scripts that used the old `dt2w` attribute can use `power/wakeup` on the same
SPI device and write `enabled` or `disabled`. The Helper reapplies its own
setting when installed.

This version brings in the folio lid switch, updated haptics, the Gunyah
watchdog and experimental Gunyah VMs. IPv4 and IPv6 policy routing for
Waydroid and Mihomo TUN comes from the upstream kernel configuration. The
Iris initialization recovery patch 1064 remains in the custom series.
Tablet boot, wake behavior and standby power still need device validation.

## 0.7.0 (2026-12-03)

Updates to [kernel-t70](https://github.com/joonhoekim/tb323fu-linux/releases/tag/kernel-t70)
(`1ae3b92`), with 216 upstream and 31 custom patches on Linux v7.3.
Patch 0229 fixes intermittent internal-display stalls with the dual DSI links.
Patch 0230 fixes an early boot hang that upstream reproduced on ROW ZUI
18.0.12.187 and China-market ZUXOS 2.0.12.043.

Downstream patch 1064 tears down the Iris video decoder's firmware and hardware
state after core initialization fails so another open can try again. Patches
1070 and 1071 add experimental double-tap-to-wake for the Novatek touch and
panel. The feature is off by default. Write `1` to
`/sys/bus/spi/devices/spi0.0/dt2w` as root to enable it at the next screen-off,
or `0` to disable it. GNOME wake behavior, suspend, standby power and real
decoder recovery still need tablet validation.

## 0.6.2 (2026-11-30)

Updates to upstream [`dda44cb`](https://github.com/joonhoekim/tb323fu-linux/commit/dda44cb20d8a1ac41e7a465b6f276e1d08e85fb0),
with 214 upstream patches and 28 custom patches on Linux v7.3. The kernel
retains the [t67](https://github.com/joonhoekim/tb323fu-linux/releases/tag/kernel-t67)
compatibility suffix. Patch 0227 raises GPU DDR bandwidth votes at 826–1000 MHz.
The source also includes the post-t67 DisplayPort hotplug fixes (0155 and 0228)
for resume after unplugging a display during suspend.

The source incorporates USB-C routing dependencies and sensor-proxy restart
fixes in the platform packages and rootfs builders. Install the updated platform
files for those userspace changes. BH201 microSD calibration remains opt-in.
Autofocus stays at 0.2.0. Device validation is pending.

## 0.6.1 (2026-11-26)

Updates to [kernel-t66](https://github.com/joonhoekim/tb323fu-linux/releases/tag/kernel-t66)
(`2954bc8`), with 212 upstream patches and 28 custom kernel patches on Linux v7.3.
Patches 0224–0226 add BH201 microSD retimer support and replace the t65
static cap (0223). The slot runs at 100 MHz by default. Set
`sd_retimer_o2.calibrate=1` to try calibration and 202 MHz operation. Upstream
reports tests on two cards. Device validation of this san-flavored build is pending.

The TUN routing, RTC restore, DP-audio and Magic Mouse support continue to ship.
Libcamera autofocus stays at 0.2.0. The
[published t66 build](https://github.com/zhujunsan/tb323fu-linux/releases/tag/san-v0.6.1-t66-gd2b5402b49de)
passed [kernel CI](https://github.com/zhujunsan/tb323fu-linux/actions/runs/45746055433).

## 0.6.0 (2026-11-25, testing)

Updates to [kernel-t65](https://github.com/joonhoekim/tb323fu-linux/releases/tag/kernel-t65)
(`38f6c9a`), with 210 upstream patches and 28 custom kernel patches on Linux v7.3.
The interim [t64 release](https://github.com/joonhoekim/tb323fu-linux/releases/tag/kernel-t64)
updated DPU idle-refresh timeouts, AW86937 haptics and the second DSI link.
T65 caps microSD at 100 MHz to avoid read errors observed at 202 MHz, with lower
peak throughput. [Open Device Helper 0.4.10](https://github.com/joonhoekim/tb323fu-linux/releases/tag/helper-v0.4.10)
uses a clean shutdown path when switching to Android from a running Linux root.

The [downstream y18–y20 refresh](https://github.com/bobsixsixsix-boop/legion-y700-gen5/commit/39ac88f88dd395faebe05d7f27caf4d3b9d99f3b)
builds on t52. Its y18 backports are already represented in the newer upstream
base. The y20 change `CONFIG_HID_MAGICMOUSE=m` is enabled for the custom profile,
so Magic Mouse 2 can use the in-tree driver for scrolling and middle click.
Downstream's KDE dock and window management target a separate desktop stack.
The proposed AOSS/QMP statistics patch (1059) is still queued downstream.

Autofocus stays at 0.2.0. The TUN routing, RTC restore and DP-audio components
continue to ship in the custom build. Device boot and peripheral tests are pending.

## 0.5.0 (2026-11-20, testing)

Updates upstream to kernel-t63 / `38caae7`, with 203 upstream patches and
28 custom patches. Linux is pinned to v7.3 (`c03c1a1`).

- Disables direct PMIC RTC-to-system-clock initialization (0214), preventing
  the clock from jumping back toward 1970 after systemd restores saved time.
  The custom Android TOD-offset restore continues to provide offline time.
- Adds the fixed permanent Wi-Fi MAC patches (0209-0210). Install the platform
  files from Open Device Helper 0.4.9 for the matching ath12k module option.
- Replaces the earlier USB/DP-only patches with the reviewed v4 series
  (0211-0213) and adds the stock 6 mA microSD pad drive (0215).

The existing DP-audio and RTC companion archives are included. Kernel updates
alone do not install their userspace components. Autofocus remains 0.2.0.
Publication requires a successful audit and kernel CI build. Device boot,
suspend, network and audio behavior still need validation on this tablet.

## 0.4.0 (2026-11-14, testing)

Updates upstream to `1508c24`: DisplayPort/HDMI audio (patch 0207, audio
topology and UCM) and resilient DSP startup. Linux stays v7.3; the helper ABI
suffix stays t61 because upstream has not published a newer numbered kernel.
The t61 release is now only a baseline reference, not an identical kernel input.
All 28 custom patches and the independent libcamera 0.2.0 component are retained.

Includes the previously committed TUN/policy-routing configuration and Qualcomm
RTC restore files. Kernel updates do not install userspace automatically.
`kernel-artifacts.tar.gz` includes `dp-audio-userspace.tar.gz`; extract that
archive, then run `sudo sh custom/audio/install.sh` from its extracted root.
Install the matching kernel and reboot to load the new DSP topology. The RTC
archive remains separate; install it with `sudo sh custom/rtc/install.sh`.

Upstream reports DP and HDMI playback and normal unplug fallback; an application
stream pinned to the display can require an application restart after unplug.
Audio over MST remains untested. This release requires a successful full CI
build and artifact verification; local source checks are not hardware validation.
See [the synchronization report](UPSTREAM-SYNC-2026-11-14.md) for downstream review.

## 0.3.0 (2026-11-08, testing)

Updates the upstream base to kernel-t61 / `3cc8131`, with 198 upstream patches
and all 28 custom patches. Adds upstream DisplayPort MST, external-display boot
and suspend/resume fixes, built-in dwc3 glue, and the Iris restricted-IOVA fix.
8K HEVC Main10 still does not decode; the upstream fix prevents a tablet reset.
The kernel identity ends in `-tb323fu-t61`, preserving stock helper comparisons.

Autofocus remains package `0.7.0-1ubuntu2+san0.2.0`; its code and ABI did not
change. Autofocus has its own version in `custom/libcamera/version.json`.
Existing autofocus installations need no package change for this kernel update.
See [the sync report](UPSTREAM-SYNC-2026-11-08.md) for scope and release delivery.

## 0.2.0 (2026-11-07, testing)

Based on the locked upstream kernel-t59 inputs (Linux v7.3). The complete
28-patch y16 stack from downstream commit
`4240ea715133574fd335f2e1631a450f09c8c16e` is selected in its original order.
This adds 23 patches to the five-patch device-booted build. Only 1041 retains
the previously documented adaptation (omit the personal module marker).
All other patch files preserve the pinned downstream bytes and headers.

Includes video decode controls/corrections, battery reporting, Wi-Fi
compatibility and timing, GPU recovery, gamma blob bounds validation, memlat
tuning, SMP2P and UHID corrections, SSBS signal-return policy and SDI handling.
1033 depends on 1032. The system-domain-off experiment (1043) remains disabled
by default; importing the interface does not enable runtime system collapse.
MLO is disabled by default by 00y3; 160 MHz remains enabled by default by 00y4.
1058 only disables SDI when download mode is switched off; it does not itself
install a service to switch download mode off.

The version source is `custom/version.json`. Kernel releases use:

```
7.3.0-san-v0.2.0-b<RUN>.<ATTEMPT>-tb323fu-t59
```

The custom semantic version identifies the patch/configuration batch; the build
identity distinguishes rebuilt module trees. The final `-tb323fu-t59` is the
existing helper and release-tool compatibility contract: the helper reads 59
rather than 0, so t59 is no longer spuriously newer. A genuinely newer upstream
t60 is still offered when using the upstream update source. We do not inflate
the upstream serial or suppress real upstream updates.

This does not add automatic ordering of multiple custom versions on the same
upstream tNN to the stock helper. Such builds can be inspected/installed as
local files; a dedicated custom update feed needs a separate protocol change.
CI artifacts carry the custom version in their name and include
`custom-version.json`, the exact kernel release, patch selection and source lock.
CI builds are testing artifacts, not a hardware-validated stable release.

This release also builds the separate libcamera autofocus/lens-power component
as `0.7.0-1ubuntu2+san0.2.0` for Ubuntu 26.04 ARM64. Its five patches and
source-locked build/install/device-check scripts are in `custom/libcamera/`.
The dedicated autofocus workflow ships seven matching packages and the modified
source package; installing only the kernel does not install the camera fix.
The y17 initramfs filesystem-check work is tracked independently.

## Previous five-patch build

CI 42163956147 selected 1041, 1046, 1047, 1048 and 1052. On 2026-11-07 the owner
reported successful tablet startup and working dual boot. This is not a claim
of per-feature, throughput, power or codec test coverage.
