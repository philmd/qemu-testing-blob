# Boston / I6400 initramfs for GINVT testing

`initramfs-ginvt.cpio.gz`: a MIPS64 Release 6 little-endian initramfs
(busybox + musl) booted by QEMU's `tests/functional/mips64el/test_boston.py`
together with the Debian bookworm-backports kernel
`linux-image-6.12.95+deb12-mips64r6el` on `-M boston -cpu I6400 -smp 4`.

That kernel enables MMID (Config5.MI) and uses the GINVT instruction to
flush remote TLBs, which `/init` stresses with short-lived processes.
The kernel is not stored here: it comes from the Debian archive.

sha256: `eb000c38c7ba4291fab45e83600c2bd5ce6d91cbd8794e4604a07e116fbe3cd7`
(3363363 bytes)

## Content

- the root filesystem of groeck's `rootfs.mipsel64r6_n64.ext2.gz`
  (md5 `cef50603d3f96cb953fc46175a2e19d4`), from
  https://github.com/groeck/linux-build-test/tree/master/rootfs/mipsel64
- `/init` replaced by [init.sh](init.sh): mounts proc, sysfs and devtmpfs,
  prints `INIT-START cpus=N`, runs 8 background jobs (a counting loop and
  a `dd | md5sum` pipeline), prints `WORKLOAD-DONE`, then `reboot -f`
  (run QEMU with `-no-reboot` to exit).
- `/dev/console` and `/dev/null`, as a second concatenated cpio
  ([make-nodes.py](make-nodes.py)), since `mknod` is not permitted in a
  rootless container. The kernel accepts concatenated gzip'ed archives.

## Reproduce

Needs `podman` or `docker`, and network access:

    ./build.sh

It runs [build-in-container.sh](build-in-container.sh) in a
`debian:trixie` container, checks the md5 of the downloaded rootfs,
and writes `initramfs-ginvt.cpio.gz` here, printing its sha256.
Timestamps and inode numbers are normalised and gzip is run with `-n`,
so the output is bit-for-bit identical when built with the same tool
versions (verified twice with the container image current at the time
of writing); a newer `debian:trixie` may produce a different, but
functionally equivalent, archive.

## Try it

    qemu-system-mips64el -M boston -cpu I6400 -smp 4 -m 1G -no-reboot \
        -display none -serial stdio \
        -kernel vmlinuz-6.12.95+deb12-mips64r6el \
        -initrd initramfs-ginvt.cpio.gz \
        -append 'console=ttyS0 panic=-1 nokaslr'

`vmlinuz-6.12.95+deb12-mips64r6el` is `boot/vmlinuz-*` extracted from the
`.deb` (`ar x`, then `tar xf data.tar.xz ./boot/vmlinuz-...`). The `-initrd`
option for the Boston board needs a QEMU with that support.
