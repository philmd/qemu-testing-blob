#!/bin/busybox sh
/bin/busybox mount -t proc proc /proc
/bin/busybox mount -t sysfs sysfs /sys
/bin/busybox mount -t devtmpfs dev /dev
echo "INIT-START cpus=$(grep -c ^processor /proc/cpuinfo)"
uname -a
# many short-lived processes plus a memory-touching pipeline: needs remote TLB flushes on SMP
i=0
while [ $i -lt 8 ]; do
    ( j=0; while [ $j -lt 400 ]; do j=$((j+1)); done; dd if=/dev/zero bs=64k count=64 2>/dev/null | md5sum >/dev/null ) &
    i=$((i+1))
done
wait
echo "WORKLOAD-DONE"
reboot -f
