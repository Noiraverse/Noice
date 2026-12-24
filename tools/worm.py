# Writes samples/worm.glb: a worm that hangs on three bones, for viewer.na and shader_test.na. It can "Wave", "Nod" and "Swell".
import json, math, struct

rings, sides = 13, 10
places, normals, joints, weights, order, swell = [], [], [], [], [], []
for r in range(rings):
    up = r / (rings - 1) * 3
    wide = 0.32 * math.sqrt(max(1 - (up / 3.05) ** 6, 0.0))
    for s in range(sides):
        a = s / sides * 2 * math.pi
        x, z = math.cos(a), math.sin(a)
        places += [x * wide, up, z * wide]
        normals += [x, 0, z]
        # Half way between two bones, a corner hangs on both.
        low = min(int(max(up - 0.5, 0)), 1) if up > 0.5 else 0
        much = min(max(up - 0.5 - low, 0), 1)
        joints += [low, low + 1, 0, 0]
        weights += [1 - much, much, 0, 0]
        fat = math.exp(-((up - 1.2) * 2) ** 2) * 0.4
        swell += [x * fat, 0, z * fat]
for r in range(rings - 1):
    for s in range(sides):
        a, b = r * sides + s, r * sides + (s + 1) % sides
        order += [a, a + sides, b, b, a + sides, b + sides]
top = len(places) // 3
places += [0, 3.02, 0]; normals += [0, 1, 0]; joints += [1, 2, 0, 0]; weights += [0, 1, 0, 0]; swell += [0, 0, 0]
for s in range(sides):
    order += [(rings - 1) * sides + s, top, (rings - 1) * sides + (s + 1) % sides]

data, views, accessors = b"", [], []

def add(values, kind, form, code):
    global data
    each = {"SCALAR": 1, "VEC3": 3, "VEC4": 4, "MAT4": 16}[kind]
    count = len(values) // each
    views.append({"buffer": 0, "byteOffset": len(data), "byteLength": len(values) * struct.calcsize(code)})
    data += struct.pack("<%d%s" % (len(values), code), *values)
    data += b"\0" * (-len(data) % 4)
    accessor = {"bufferView": len(views) - 1, "componentType": form, "count": count, "type": kind}
    if kind == "VEC3" or kind == "SCALAR" and code == "f":
        accessor["min"] = [min(values[i::each]) for i in range(each)]
        accessor["max"] = [max(values[i::each]) for i in range(each)]
    accessors.append(accessor)
    return len(accessors) - 1

def floats(values, kind):
    return add([round(v, 5) for v in values], kind, 5126, "f")

def turned(degrees, axis):
    s = math.sin(math.radians(degrees) / 2)
    return [s if axis == k else 0 for k in range(3)] + [math.cos(math.radians(degrees) / 2)]

mesh = {"attributes": {"POSITION": floats(places, "VEC3"), "NORMAL": floats(normals, "VEC3"), "JOINTS_0": add(joints, "VEC4", 5121, "B"), "WEIGHTS_0": floats(weights, "VEC4")},
        "indices": add(order, "SCALAR", 5123, "H"), "material": 0, "targets": [{"POSITION": floats(swell, "VEC3")}]}
one = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0]
before = floats(one + [0, 0, 0, 1] + one + [0, -1, 0, 1] + one + [0, -2, 0, 1], "MAT4")
times = floats([0, 0.5, 1, 1.5, 2], "SCALAR")
waves = [floats(sum((turned(d * k, 2) for d in [0, 30, 0, -30, 0]), []), "VEC4") for k in (1, 1.2)]
nods = floats(sum((turned(d, 0) for d in [0, 50, 0, 50, 0]), []), "VEC4")
swells = floats([0, 1, 0, 1, 0], "SCALAR")

def move(name, tracks):
    return {"name": name, "samplers": [{"input": times, "output": out} for _, _, out in tracks],
            "channels": [{"sampler": i, "target": {"node": node, "path": path}} for i, (node, path, _) in enumerate(tracks)]}

file = {
    "asset": {"version": "2.0", "generator": "tools/worm.py"}, "scene": 0, "scenes": [{"nodes": [0, 1]}],
    "nodes": [{"name": "Worm", "mesh": 0, "skin": 0}, {"name": "Foot", "children": [2]}, {"name": "Middle", "translation": [0, 1, 0], "children": [3]}, {"name": "Head", "translation": [0, 1, 0]}],
    "meshes": [{"primitives": [mesh], "weights": [0]}],
    "skins": [{"joints": [1, 2, 3], "inverseBindMatrices": before}],
    "materials": [{"pbrMetallicRoughness": {"baseColorFactor": [0.2, 0.55, 0.12, 1], "metallicFactor": 0, "roughnessFactor": 0.45}}],
    "animations": [move("Wave", [(2, "rotation", waves[0]), (3, "rotation", waves[1])]), move("Nod", [(3, "rotation", nods)]), move("Swell", [(0, "weights", swells)])],
    "accessors": accessors, "bufferViews": views, "buffers": [{"byteLength": len(data)}],
}
words = json.dumps(file, separators=(",", ":")).encode()
words += b" " * (-len(words) % 4)
with open("samples/worm.glb", "wb") as out:
    out.write(struct.pack("<4sII", b"glTF", 2, 28 + len(words) + len(data)))
    out.write(struct.pack("<I4s", len(words), b"JSON") + words + struct.pack("<I4s", len(data), b"BIN\0") + data)
