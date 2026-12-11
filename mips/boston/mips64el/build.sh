#!/bin/sh
# Rebuild initramfs-ginvt.cpio.gz (needs podman or docker, and network).
set -e
cd "$(dirname "$0")"
ENGINE=${ENGINE:-$(command -v podman || command -v docker)}
$ENGINE run --rm -v "$PWD":/w docker.io/library/debian:trixie \
    sh /w/build-in-container.sh
