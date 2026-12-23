import os
import re
import sys
import struct
from collections import Counter

lib = os.environ["LIB44"]

with open("outputs/final/alu_final.def") as f:
    data = f.read()

section = re.search(
    r'^COMPONENTS\s+(\d+)\s*;(.*?)^END COMPONENTS',
    data, re.M | re.S
)

if not section:
    raise RuntimeError("DEF component section missing")

expected = Counter(re.findall(
    r'^\s*-\s+\S+\s+(\S+)',
    section.group(2), re.M
))

if sum(expected.values()) != int(section.group(1)):
    raise RuntimeError("DEF component count mismatch")

def read_gds(path):

    cells = {}
    refs = {}
    current = None
    ended = False

    with open(path, "rb") as f:

        while True:

            header = f.read(4)

            if not header:
                break

            length, record, dtype = struct.unpack(">HBB", header)

            if length < 4:
                raise RuntimeError("Invalid GDS record")

            payload = f.read(length - 4)

            if len(payload) != length - 4:
                raise RuntimeError("Truncated GDS record")

            if record == 0x06:

                current = payload.rstrip(b'\0').decode("ascii")

                cells[current] = 0

                refs[current] = Counter()

            elif record == 0x12 and current:

                name = payload.rstrip(b'\0').decode("ascii")

                refs[current][name] += 1

            elif record in (0x08, 0x09, 0x2D) and current:

                cells[current] += 1

            elif record == 0x07:

                current = None

            elif record == 0x04:

                ended = True

                break

    if not ended:
        raise RuntimeError("GDS ENDLIB record missing")

    return cells, refs

print("DEF physical instances: %d" % sum(expected.values()))
print("Required cell types: %d" % len(expected))

cells, refs = read_gds(lib + "/gds/gsclib045.gds")

with open(lib + "/cdl/gsclib045.cdl") as f:

    cdl = set(re.findall(
        r'^\s*\.SUBCKT\s+(\S+)',
        f.read(), re.M | re.I
    ))

with open(lib + "/lef/gsclib045_macro.lef") as f:

    lef = set(re.findall(
        r'^\s*MACRO\s+(\S+)',
        f.read(), re.M
    ))

missing_lef = sorted(set(expected) - lef)
missing_gds = sorted(set(expected) - set(cells))
missing_cdl = sorted(set(expected) - cdl)

print("Missing LEF cells: %s" % missing_lef)
print("Missing GDS cells: %s" % missing_gds)
print("Missing CDL cells: %s" % missing_cdl)

if missing_lef or missing_gds or missing_cdl:
    raise RuntimeError("Library compatibility check failed")

empty = sorted(name for name in expected
               if not cells[name] and not refs[name])

if empty:
    raise RuntimeError("Empty source GDS cells: %s" % empty)

if len(sys.argv) == 1:

    mapping = {}

    with open(
        lib + "/oa22/gsclib045/gsclib045.layermap"
    ) as f:

        for line in f:

            fields = line.split()

            if len(fields) == 4 and not line.startswith("#"):

                name, purpose, layer, datatype = fields

                mapping[(name, purpose)] = (layer, datatype)

    with open("scripts/innovus_gds.map", "w") as f:

        for n in range(1, 12):

            name = "Metal%d" % n

            layer, datatype = mapping[(name, "drawing")]

            for obj in ("NET", "SPNET", "VIA"):

                f.write("%s %s %s %s\n" %
                        (name, obj, layer, datatype))

            pin_layer, pin_type = mapping[(name, "pin")]

            f.write("%s PIN %s %s,%s\n" %
                    (name, layer, datatype, pin_type))

            label_layer, label_type = mapping[(name, "label")]

            for obj in ("PIN", "SPNET"):

                f.write("NAME %s/%s %s %s\n" %
                        (name, obj, label_layer, label_type))

        for n in range(1, 11):

            name = "Via%d" % n

            layer, datatype = mapping[(name, "drawing")]

            f.write("%s VIA %s %s\n" %
                    (name, layer, datatype))

        layer, datatype = mapping[("prBoundary", "drawing")]



    print("Innovus layer map created successfully")
    print("===== GDS PREFLIGHT PASSED =====")

else:

    final_cells, final_refs = read_gds(sys.argv[1])

    top = "alu8_pipeline"

    if top not in final_cells:
        raise RuntimeError("Final GDS top structure missing")

    missing = sorted(set(expected) - set(final_cells))

    unresolved = sorted(set(
        ref for group in final_refs.values()
        for ref in group
        if ref not in final_cells
    ))

    mismatched = sorted(
        name for name in expected
        if final_refs[top][name] != expected[name]
    )

    print("Final GDS structures: %d" % len(final_cells))
    print("Top level: %s" % top)
    print("Missing cell structures: %s" % missing)
    print("Unresolved references: %s" % unresolved)
    print("Instance count mismatches: %s" % mismatched)
    print("Top-level geometry elements: %d" % final_cells[top])

    if missing or unresolved or mismatched:
        raise RuntimeError("Final GDS hierarchy requires inspection")

    print("===== GDS HIERARCHY CHECK PASSED =====")
