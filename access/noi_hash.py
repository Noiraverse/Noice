#!/usr/bin/env python3
"""The fingerprint that Noi writes for a library, as `noi add` works it out.

    python3 noi_hash.py libraries/noice noice.na areas.na ...       a library of several files, the main one first
    python3 noi_hash.py libraries sha256.na                         a library of one file
"""
import hashlib
import sys

folder, files = sys.argv[1], sys.argv[2:]
one = lambda data: hashlib.sha256(data).hexdigest()
contents = [open(folder + "/" + f, "rb").read() for f in files]
if len(files) == 1:
    print(one(contents[0]))
else:
    print(one("".join(f"{f} {one(c)}\n" for f, c in zip(files, contents)).encode()))
