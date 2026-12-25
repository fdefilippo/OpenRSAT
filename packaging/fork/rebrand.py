#!/usr/bin/env python3
"""Mark the sources as an unofficial build: rebrand.py APP VERSION SUFFIX

Changes the version shown by the application and the title of the main window.
The title is also in the catalogs, so it is replaced there too.
"""
import pathlib
import re
import sys

app, version, suffix = sys.argv[1:4]
root = pathlib.Path(__file__).resolve().parents[2]


def replace(path, pattern, value):
    data = path.read_bytes()
    new, count = re.subn(pattern, value, data)
    if count != 1:
        sys.exit(f"{path}: expected one match, found {count}")
    path.write_bytes(new)


name = app.encode()
replace(root / "sources/version.inc", rb"VERSION = '[^']*'",
        f"VERSION = '{version}-{suffix}'".encode())
replace(root / "sources/uvisopenrsat.lfm", rb"(?m)^  Caption = 'OpenRSAT'",
        b"  Caption = '" + name + b"'")
for catalog in (root / "languages").glob("OpenRSAT.*.po"):
    replace(catalog,
            rb'(#: tvisopenrsat\.caption\r?\n(?:msgctxt [^\n]*\n)?msgid )"OpenRSAT"(\r?\nmsgstr )"[^"\n]*"',
            rb'\1"' + name + rb'"\2"' + name + b'"')
