#!/usr/bin/env python3
"""Print the C sources of mintlib's libc.a for TOS/x86, from each library
directory's SRCFILES. 68000 assembly is left out (x86/ has its C and x86
versions), as are profiling, Line-A (no Line-A on x86), the generic
syscall() (needs a generated table), libiio (stdiio) and RPC (sunrpc)."""
import re, sys

DIRS = ('argp crypt dirent gmp login mintlib misc multibyte posix pwdgrp shadow '
        'signal socket stdio stdlib string sysvipc termios time tz unix').split()
SKIP = {'mintlib/linea.c', 'mintlib/syscall.c',
        'misc/obstack.c', 'stdio/obstream.c'}      # GPL, not LGPL: programs would have to be as well

root = sys.argv[1]
out = []
for d in DIRS:
    text = open(f'{root}/{d}/SRCFILES', encoding='latin-1').read().replace('\\\n', ' ')
    m = re.search(r'^SRCFILES\s*=(.*)$', text, re.M)
    for f in (m.group(1).split() if m else []):
        if f.endswith('.c') and f'{d}/{f}' not in SKIP:
            out.append(f'{d}/{f}')
print(' '.join(out))
