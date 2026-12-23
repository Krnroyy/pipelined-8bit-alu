from collections import Counter

src = "reports/pvs/lvs/alu_source.cdl"
dst = "reports/pvs/lvs_final/alu_source_functional.cdl"

expected = {
    "FILL1": 141,
    "FILL2": 145,
    "FILL4": 74,
    "FILL8": 43,
    "FILL16": 29,
    "FILL32": 24,
    "FILL64": 20
}

with open(src) as f:
    lines = f.readlines()

current = None
verified = set()
removed = Counter()
result = []

for line in lines:

    parts = line.strip().split()
    upper = [p.upper() for p in parts]

    if not parts or parts[0].startswith("*"):
        result.append(line)
        continue

    if upper[0] == ".SUBCKT":

        current = upper[1]

        if current in expected:
            assert upper[2:] == ["VDD", "VSS"]
            verified.add(current)

    elif upper[0] == ".ENDS":
        current = None

    elif current in expected:
        raise RuntimeError(
            "Unexpected electrical content in " + current
        )

    elif current == "ALU8_PIPELINE":

        if upper[0].startswith("X") and upper[-1] in expected:

            assert upper[1:-1] == ["VDD", "VSS"]

            removed[upper[-1]] += 1
            continue

    result.append(line)

assert verified == set(expected)
assert dict(removed) == expected
assert sum(removed.values()) == 476

with open(dst, "w") as f:
    f.writelines(result)

print("===== VERIFIED FILLER CELLS =====")

for cell in sorted(removed):
    print("%s : %d" % (cell, removed[cell]))

print("Total verified and excluded: %d" % sum(removed.values()))
print("Original CDL preserved")
print("New LVS comparison CDL: " + dst)
