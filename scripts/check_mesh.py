#!/usr/bin/env python3
"""Validate STL and 3MF meshes using only the standard library.

  check_mesh.py FILE...             each mesh is closed, one piece, on the bed
  check_mesh.py --compare DIR DIR   same parts, with the same size and volume
"""
import struct
import sys
import xml.etree.ElementTree as ET
import zipfile
from collections import Counter
from pathlib import Path

NS = "{http://schemas.microsoft.com/3dmanufacturing/core/2015/02}"


def load_stl(path):
    data = path.read_bytes()
    count = struct.unpack_from("<I", data, 80)[0]
    if len(data) != 84 + 50 * count:
        raise ValueError("not a valid binary STL")
    index, tris = {}, []
    for i in range(count):
        c = struct.unpack_from("<9f", data, 84 + 50 * i + 12)
        tris.append(tuple(index.setdefault(c[j:j + 3], len(index)) for j in (0, 3, 6)))
    return list(index), tris


def load_3mf(path):
    verts, tris = [], []
    with zipfile.ZipFile(path) as archive:
        name = next(n for n in archive.namelist() if n.lower().endswith(".model"))
        root = ET.fromstring(archive.read(name))
    if root.get("unit", "millimeter") != "millimeter":
        raise ValueError("3MF is not in millimetres")
    for mesh in root.iter(NS + "mesh"):
        base = len(verts)
        verts += [tuple(float(v.get(a)) for a in "xyz") for v in mesh.iter(NS + "vertex")]
        tris += [tuple(base + int(t.get(a)) for a in ("v1", "v2", "v3"))
                 for t in mesh.iter(NS + "triangle")]
    return verts, tris


def measure(path):
    path = Path(path)
    verts, tris = (load_3mf if path.suffix == ".3mf" else load_stl)(path)
    if not tris:
        raise ValueError("mesh is empty")

    # Closed and consistently oriented: each directed edge is matched by its reverse
    edges = Counter()
    parent = list(range(len(verts)))

    def find(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    volume = 0.0
    for a, b, c in tris:
        if len({a, b, c}) < 3:
            continue  # collapsed by STL's 32-bit rounding
        edges.update(((a, b), (b, c), (c, a)))
        parent[find(a)] = find(b)
        parent[find(b)] = find(c)
        (ax, ay, az), (bx, by, bz), (cx, cy, cz) = verts[a], verts[b], verts[c]
        volume += (ax * (by * cz - bz * cy) - ay * (bx * cz - bz * cx)
                   + az * (bx * cy - by * cx)) / 6
    bad = sum(1 for (a, b), n in edges.items() if edges.get((b, a), 0) != n)
    if bad:
        raise ValueError(f"{bad} open or inconsistent edges")
    pieces = len({find(i) for edge in edges for i in edge})
    if pieces != 1:
        raise ValueError(f"{pieces} separate pieces, expected 1")
    if volume <= 0:
        raise ValueError("mesh is inside out")

    low = [min(v[i] for v in verts) for i in range(3)]
    high = [max(v[i] for v in verts) for i in range(3)]
    if abs(low[2]) > 0.001:
        raise ValueError(f"does not sit on the bed (z = {low[2]:.3f})")
    return [h - l for h, l in zip(high, low)], volume / 1000


def main(args):
    failed = False
    if args[:1] == ["--compare"]:
        a, b = map(Path, args[1:3])
        files = {str(p.relative_to(d)) for d in (a, b)
                 for sub in ("stl", "3mf") for p in (d / sub).glob("*.*")}
        if not files:
            print("ERROR: nothing to compare")
            return 1
        for name in sorted(files):
            try:
                (s1, v1), (s2, v2) = measure(a / name), measure(b / name)
                same = (all(abs(p - q) < 0.02 for p, q in zip(s1, s2))
                        and abs(v1 - v2) < 0.002 * v1)
                message = "matches" if same else "STALE: run 'make models' and commit"
            except (OSError, ValueError) as err:
                same, message = False, f"ERROR: {err}"
            print(f"{name}: {message}")
            failed |= not same
        return failed
    if not args:
        print(__doc__)
        return 1
    for name in args:
        try:
            size, volume = measure(name)
            print(f"{name}: ok, {' x '.join(f'{s:.1f}' for s in size)} mm, {volume:.1f} cm3")
        except (OSError, ValueError, StopIteration) as err:
            print(f"{name}: ERROR: {err}")
            failed = True
    return failed


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
