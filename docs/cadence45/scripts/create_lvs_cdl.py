import os
import re
from collections import Counter

lib = os.environ["LIB44"]

with open(lib + "/cdl/gsclib045.cdl") as f:
    library_cdl = f.read()

with open("outputs/final/alu_final_physical.v") as f:
    verilog = f.read()

with open("outputs/final/alu_final.def") as f:
    def_data = f.read()

cdl_joined = re.sub(r'\n\s*\+', ' ', library_cdl)

subckts = {}

for name, pins in re.findall(
    r'^\s*\.SUBCKT\s+(\S+)\s+([^\r\n]+)',
    cdl_joined, re.M | re.I
):
    subckts[name] = pins.split()

verilog = re.sub(r'/\*.*?\*/', '', verilog, flags=re.S)
verilog = re.sub(r'//[^\n]*', '', verilog)

module = re.search(
    r'\bmodule\s+alu8_pipeline\b(.*?)\bendmodule\b',
    verilog, re.S
)

if not module:
    raise RuntimeError("Top module not found")

section = re.search(
    r'^COMPONENTS\s+(\d+)\s*;(.*?)^END COMPONENTS',
    def_data, re.M | re.S
)

if not section:
    raise RuntimeError("DEF component section missing")

expected = Counter(re.findall(
    r'^\s*-\s+\S+\s+(\S+)',
    section.group(2), re.M
))

if sum(expected.values()) != int(section.group(1)):
    raise RuntimeError("DEF instance count mismatch")

actual = Counter()

instances = []

nc_count = 0

for statement in module.group(1).split(';'):

    match = re.match(
        r'^\s*(\w+)\s+(\S+)\s*\((.*)\)\s*$',
        statement, re.S
    )

    if not match:
        continue

    cell, inst, connections = match.groups()

    if cell not in subckts:
        continue

    inst = inst.replace('\\', '')

    pins = {}

    for pin, net in re.findall(
        r'\.(\w+)\s*\(\s*([^()]*)\s*\)',
        connections, re.S
    ):
        pins[pin.upper()] = net.strip().replace('\\', '')

    ordered = []

    for pin in subckts[cell]:

        key = pin.upper()

        if key not in pins:
            raise RuntimeError(
                "Missing pin %s on %s (%s)" %
                (pin, inst, cell)
            )

        net = pins[key]

        if not net:

            nc_count += 1
            net = "__NC_%d" % nc_count

        if "'" in net or "{" in net or "}" in net:

            raise RuntimeError(
                "Unsupported expression on %s: %s" %
                (inst, net)
            )

        ordered.append(net)

    instances.append(
        "X%s %s %s\n" %
        (inst, " ".join(ordered), cell)
    )

    actual[cell] += 1

print("Expected DEF instances: %d" % sum(expected.values()))
print("Converted CDL instances: %d" % sum(actual.values()))

if expected != actual:

    print("Missing instances by cell type: %s" %
          (expected - actual))

    print("Additional instances by cell type: %s" %
          (actual - expected))

    raise RuntimeError("Physical instance counts do not match")

ports = ["clk", "rst_n", "in_valid"]

ports += ["in_op[%d]" % i for i in range(2, -1, -1)]

ports += ["in_a[%d]" % i for i in range(7, -1, -1)]

ports += ["in_b[%d]" % i for i in range(7, -1, -1)]

ports += ["out_valid"]

ports += ["out_result[%d]" % i for i in range(7, -1, -1)]

ports += ["out_zero", "out_carry", "out_overflow"]

ports += ["VDD", "VSS"]

output = "reports/pvs/lvs/alu_source.cdl"

with open(output, "w") as f:

    f.write("* ALU physical LVS reference netlist\n")

    f.write(".SUBCKT alu8_pipeline %s\n" %
            " ".join(ports))

    for inst in instances:
        f.write(inst)

    f.write(".ENDS alu8_pipeline\n\n")

    f.write(library_cdl)

print("CDL top pins: %d" % len(ports))
print("Explicitly unconnected pins: %d" % nc_count)
print("CDL source created: %s" % output)
print("===== LVS SOURCE VERIFIED =====")
