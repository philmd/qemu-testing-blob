#!/usr/bin/env python3
# Write a gzipped 'newc' cpio holding the device nodes the kernel needs
# before it can open /dev/console. Done here because mknod is not
# permitted in a rootless container.
import gzip, sys

def entry(name, mode, rmaj, rmin, ino):
    nm = name.encode() + b'\0'
    # ino, mode, uid, gid, nlink, mtime, filesize, dev major/minor,
    # rdev major/minor, namesize, check
    fields = (ino, mode, 0, 0, 1, 0, 0, 0, 0, rmaj, rmin, len(nm), 0)
    out = ('070701' + ''.join('%08x' % v for v in fields)).encode() + nm
    out += b'\0' * (-len(out) % 4)
    return out

data = entry('dev', 0o040755, 0, 0, 1)
data += entry('dev/console', 0o020600, 5, 1, 2)
data += entry('dev/null', 0o020666, 1, 3, 3)
data += entry('TRAILER!!!', 0, 0, 0, 0)
with open(sys.argv[1], 'wb') as f:
    f.write(gzip.compress(data, mtime=0))
