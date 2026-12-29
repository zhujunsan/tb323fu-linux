#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Native ARM64 Ubuntu 24.04 build host. No device firmware is needed.
set -euo pipefail
test "$(uname -m)" = aarch64
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  build-essential git python3 clang-18 llvm-18 lld-18 libclang-18-dev flex bison \
  libssl-dev libelf-dev bc dwarves kmod cpio squashfs-tools \
  busybox-static console-setup-linux wireless-regdb zstd ccache

# v7.4 enables the Rust Binder driver; pin the upstream-tested Rust/bindgen versions.
rustup toolchain install 1.99.1 --profile minimal --component rust-src --component rustfmt
rustup override set 1.99.1
cargo install --locked --version 0.72.1 bindgen-cli
