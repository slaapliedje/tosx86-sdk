#!/usr/bin/env python3
"""makevar.py FILE VAR: print the words of a make variable assigned in FILE
(VAR = a \\ b ...), for source lists kept in other projects' make files.
$(OTHER) references to variables of the same file are expanded (gemlib's
COBJS lists its VDI files that way); unknown ones are dropped."""
import re, sys

text = open(sys.argv[1], encoding='latin-1').read().replace('\\\n', ' ')
defs = {m.group(1): m.group(2) for m in re.finditer(r'^([A-Za-z_][A-Za-z0-9_]*)\s*=(.*)$', text, re.M)}

def expand(name, seen=()):
    if name in seen or name not in defs:
        return []
    words = []
    for w in defs[name].split():
        ref = re.fullmatch(r'\$\(([A-Za-z_][A-Za-z0-9_]*)\)', w)
        words += expand(ref.group(1), seen + (name,)) if ref else [w]
    return words

print(' '.join(expand(sys.argv[2])))
