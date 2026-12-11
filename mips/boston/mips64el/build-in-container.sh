#!/bin/sh
# Runs inside a Debian container, with this directory mounted on /w.
set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null
apt-get install -y -qq --no-install-recommends \
    e2fsprogs cpio gzip curl ca-certificates python3 >/dev/null
cd /tmp
B=https://raw.githubusercontent.com/groeck/linux-build-test/master/rootfs/mipsel64
R=rootfs.mipsel64r6_n64.ext2.gz
curl -sSfL -O $B/$R -O $B/$R.md5
echo "$(cut -d' ' -f1 $R.md5)  $R" | md5sum -c
gunzip $R
mkdir tree
debugfs -R 'rdump / /tmp/tree' ${R%.gz} >/dev/null 2>&1
cd tree
install -m 755 /w/init.sh init
find . -exec touch -h -d @0 {} +
find . | sort | cpio -o -H newc --reproducible --quiet 2>/dev/null | gzip -9n > /tmp/rootfs.cpio.gz
python3 /w/make-nodes.py /tmp/nodes.cpio.gz
# The kernel accepts concatenated gzip'ed cpio archives.
cat /tmp/rootfs.cpio.gz /tmp/nodes.cpio.gz > /w/initramfs-ginvt.cpio.gz
sha256sum /w/initramfs-ginvt.cpio.gz
