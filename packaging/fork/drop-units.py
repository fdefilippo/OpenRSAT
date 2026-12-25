#!/usr/bin/env python3
"""Remove units from the mORMot2 package: drop-units.py UNIT...

The assembler of current Xcode versions rejects the code that FPC generates for
some units on macOS Intel ("non-private labels cannot appear between
.cfi_startproc / .cfi_endproc"). They are database drivers that OpenRSAT does
not use.
"""
import pathlib
import re
import sys

folder = pathlib.Path(__file__).resolve().parents[2] / "submodules/mORMot2/packages/lazarus"
lpk = folder / "mormot2.lpk"
text = lpk.read_bytes().decode()
start, end = text.index("<Files Count="), text.index("</Files>")
items = re.findall(r"<Item\d+>(.*?)</Item\d+>", text[start:end], re.S)
keep = [i for i in items if re.search(r'UnitName Value="([^"]*)"', i)[1] not in sys.argv[1:]]
files = f'<Files Count="{len(keep)}">\n'
files += "".join(f"      <Item{n}>{item}</Item{n}>\n" for n, item in enumerate(keep, 1))
lpk.write_bytes((text[:start] + files + "    " + text[end:]).encode())

source = folder / "mormot2.pas"
code = source.read_bytes().decode()
for unit in sys.argv[1:]:
    code = re.sub(rf"\b{re.escape(unit)},\s*", "", code)
source.write_bytes(code.encode())
print(f"mormot2.lpk: {len(items)} -> {len(keep)} files")
