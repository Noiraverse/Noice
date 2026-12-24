#!/usr/bin/env python3
"""Writes the licenses of everything that is built into the helper for one system into one text.

    python3 licenses.py x86_64-unknown-linux-gnu > LICENSES.txt

The packages and their versions come from Cargo.lock, and the texts from the packages' own files.
"""
import glob
import json
import os
import subprocess
import sys

target = sys.argv[1]
here = os.path.dirname(os.path.abspath(__file__))
found = subprocess.run(
    ["cargo", "metadata", "--format-version", "1", "--locked", "--filter-platform", target],
    cwd=here, check=True, capture_output=True, text=True).stdout
data = json.loads(found)
packages = {p["id"]: p for p in data["packages"]}

# Only what the helper itself is made of, without what merely builds or tests other packages.
nodes = {n["id"]: n for n in data["resolve"]["nodes"]}
used, todo = set(), [data["resolve"]["root"]]
while todo:
    at = todo.pop()
    if at in used:
        continue
    used.add(at)
    for dep in nodes[at]["deps"]:
        if any(kind["kind"] in (None, "build") for kind in dep["dep_kinds"]):
            todo.append(dep["pkg"])

out = ["The helper noice_access for " + target + " is made of these packages. Each one's license follows its name.", ""]
chosen = sorted((packages[i] for i in used), key=lambda p: (p["name"], p["version"]))
for p in chosen:
    out.append(f"{p['name']} {p['version']}  ({p['license']})  {p.get('repository') or ''}".rstrip())
# The packages of AccessKit come without the texts, so they are kept in `licenses`, from
# https://github.com/AccessKit/accesskit (LICENSE-MIT and LICENSE-APACHE).
ours = sorted(glob.glob(os.path.join(here, "licenses", "accesskit-*")))
texts, missing = {}, []
for p in chosen:
    folder = os.path.dirname(p["manifest_path"])
    files = sorted(f for f in glob.glob(os.path.join(folder, "*"))
                   if os.path.isfile(f) and os.path.basename(f).upper().startswith(("LICENSE", "LICENCE", "COPYING", "UNLICENSE")))
    if not files and p["name"].startswith("accesskit"):
        files = ours
    if not files:
        missing.append(p["name"])
    for f in files:
        text = open(f, encoding="utf-8", errors="replace").read().strip()
        texts.setdefault(text, []).append(f"{p['name']} {p['version']}")
# Each text once, with the packages that carry it.
for text, names in texts.items():
    out += ["", "=" * 100, "The license of: " + ", ".join(names), "=" * 100, "", text]
sys.stdout.write("\n".join(out) + "\n")
print(f"{len(chosen)} packages for {target}, {len(texts)} license texts", file=sys.stderr)
if missing:
    sys.exit("no license text for: " + " ".join(missing))
