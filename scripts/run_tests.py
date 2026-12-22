#!/usr/bin/env python3
"""Run the OpenSCAD tests in parallel.

  run_tests.py fit      assembled parts do not collide (tests/fit.scad)
  run_tests.py params   impossible parameters are rejected

Uses the OPENSCAD and OPENSCAD_FLAGS environment variables.
"""
import os
import shlex
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OPENSCAD = [os.environ.get("OPENSCAD") or "openscad",
            *shlex.split(os.environ.get("OPENSCAD_FLAGS", ""))]
JOBS = min(8, os.cpu_count() or 1)
FIT_CASES = range(15)
BAD_PARAMS = [
    ("desiccant_holders.scad", bad) for bad in (
        "arc_height=230", "arc_span=119", "hub_d=60", "slot=9",
        "corner_length=140", 'part="nope"')
] + [
    ("spool_rack.scad", bad) for bad in (
        "spool_w=75", "spool_d=215", "dowel_d=50", 'part="nope"')
]


def openscad(source, define, *flags):
    with tempfile.TemporaryDirectory() as folder:
        result = subprocess.run(
            [*OPENSCAD, *flags, "-D", define, "-o", f"{folder}/out.stl", str(ROOT / source)],
            capture_output=True, text=True)
    return result.returncode, result.stdout + result.stderr


def fit(case):
    _, log = openscad("tests/fit.scad", f"case={case}", "--hardwarnings")
    if "WARNING" in log or "ERROR" in log:
        return False, f"fit case {case}: ERROR\n{log}"
    clear = "top level object is empty" in log
    if not clear and "Facets" not in log:
        return False, f"fit case {case}: no result\n{log}"
    passed = clear != (case == 0)  # case 0 collides on purpose
    return passed, f"fit case {case}: {'ok' if passed else 'FAILED'} " \
                   f"({'clear' if clear else 'collision'})"


def params(item):
    source, bad = item
    code, log = openscad(source, bad)
    passed = code != 0 and "Assertion" in log
    return passed, f"{source} {bad}: {'rejected' if passed else 'FAILED, was accepted'}"


def main(args):
    suites = {"fit": (fit, FIT_CASES), "params": (params, BAD_PARAMS)}
    if len(args) != 1 or args[0] not in suites:
        print(__doc__)
        return 2
    check, cases = suites[args[0]]
    with ThreadPoolExecutor(JOBS) as pool:
        results = list(pool.map(check, cases))
    for _, message in results:
        print(message)
    return 0 if all(passed for passed, _ in results) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
