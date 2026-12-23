#!/usr/bin/env python3
"""Tests of weight_check.py on small made-up files in a temporary folder: python3 tools/weight_check_test.py"""
import contextlib
import io
import json
import os
import struct
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import weight_check

PRESET = '[preset.0]\nname="Web"\ninclude_filter="*.json"\nexclude_filter="docs/*, scenes/animals/clay_meshes/old/*"\n'
HEN = "scenes/animals/clay_meshes/hen"


def model(triangles, indexed=True):
    def count(name, value):
        return name + b"\0" + struct.pack("<2I", 3, value)
    body = count(b"vertex_count", 9 if indexed else triangles * 3) + (count(b"index_count", triangles * 3) if indexed else b"")
    return b"RSRC" + body + b"RSRC"


def compressed(data):
    blocks = [subprocess.run(["zstd", "-qc"], input=data[i:i + 4096], capture_output=True, check=True).stdout
              for i in range(0, len(data) // 4096 * 4096 + 1, 4096)]
    return b"RSCC" + struct.pack("<3I", 2, 4096, len(data)) + struct.pack("<%dI" % len(blocks), *map(len, blocks)) + b"".join(blocks)


def png(side):
    return b"\x89PNG\r\n\x1a\n" + struct.pack(">I4s2I", 13, b"IHDR", side, side) + b"\x08\x06\0\0\0" + b"\0" * 8 + b"IEND" + b"\0" * 4


class WeightCheck(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = folder.name
        self.write("export_presets.cfg", PRESET.encode())
        self.write(HEN + "/body.res", model(900))
        self.budget = {
            "limits": {"animal": {"triangles": 1000}, "picture": {"side": 512, "wasted_bytes": 0}},
            "small_animals": [], "full_screen_pictures": [], "exceptions": {},
            "pack": {"limit": 56000000, "goal": 48000000, "growth_per_commit": 500000},
            "baseline": {"pack_bytes": 0, "parts": {}}}
        self.save()

    def write(self, path, data):
        path = os.path.join(self.root, path)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "wb") as f:
            f.write(data)

    def save(self):
        self.write("data/weight_budget.json", json.dumps(self.budget).encode())

    def exceptions(self):
        with open(os.path.join(self.root, "data/weight_budget.json")) as f:
            return json.load(f)["exceptions"]

    def run_check(self, *args):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = weight_check.main(["--project", self.root, *args])
        return code, out.getvalue()

    def test_within_limits(self):
        code, out = self.run_check("--strict")
        self.assertEqual(code, 0)
        self.assertIn("nothing new", out)

    def test_over_limit_adds_up_all_parts(self):
        self.write(HEN + "/wing.res", compressed(model(300) + b"\0" * 9000))
        self.write(HEN + "/eye.res", model(50, indexed=False))
        code, out = self.run_check()
        self.assertEqual(code, 0)
        self.assertIn("hen is too heavy: 1,250 triangles, limit 1,000 (250 over)", out)
        self.assertEqual(self.run_check("--strict")[0], 1)
        self.run_check("--accept")
        self.assertEqual(self.exceptions(), {})  # --accept alone never lets a new one in

    def test_exception_grown(self):
        self.budget["exceptions"] = {HEN: {"triangles": 1500}}
        self.save()
        self.write(HEN + "/body.res", model(1600))
        code, out = self.run_check("--strict")
        self.assertEqual(code, 1)
        self.assertIn("hen grew: 1,600 triangles, was 1,500", out)
        self.run_check("--accept")
        self.assertEqual(self.exceptions(), {HEN: {"triangles": 1500}})
        self.assertEqual(self.run_check("--strict", "--accept-heavier", HEN)[0], 0)
        self.assertEqual(self.exceptions(), {HEN: {"triangles": 1600}})

    def test_exception_shrunk(self):
        self.budget["exceptions"] = {HEN: {"triangles": 1500}}
        self.save()
        self.write(HEN + "/body.res", model(1200))
        self.assertEqual(self.run_check("--strict")[0], 0)
        self.run_check("--accept")
        self.assertEqual(self.exceptions(), {HEN: {"triangles": 1200}})
        self.write(HEN + "/body.res", model(1000))
        self.run_check("--accept")
        self.assertEqual(self.exceptions(), {})

    def test_new_heavy_picture(self):
        self.write("assets/poster.png", png(2000))
        code, out = self.run_check("--strict")
        self.assertEqual(code, 1)
        self.assertIn("poster.png is too heavy: 2,000 pixels", out)
        self.assertIn("Guessed", out)

    def test_damaged_files(self):
        self.write(HEN + "/wing.res", compressed(model(300) + os.urandom(9000))[:-3000])
        self.write(HEN + "/tail.res", model(300)[:-6])
        self.write("assets/cut.png", png(64)[:30])
        code, out = self.run_check("--strict")
        self.assertEqual(code, 1)
        self.assertEqual(out.count("could not be read"), 3)
        self.assertEqual(self.run_check("--accept")[0], 2)

    def test_excluded_files_do_not_count(self):
        before = self.run_check()[1]
        self.write("scenes/animals/clay_meshes/old/body.res", model(9000))
        self.write("docs/big.png", png(4000))
        self.assertEqual(self.run_check()[1], before)

    def test_growth_since_the_record(self):
        self.run_check("--accept")
        self.write("data/words.json", b" " * 600000)
        code, out = self.run_check("--strict")
        self.assertEqual(code, 1)
        self.assertIn("grew 0.60 MB: data", out)

    def test_missing_zstd_is_not_a_pass(self):
        self.write(HEN + "/wing.res", compressed(model(3)))
        with mock.patch.object(weight_check.shutil, "which", return_value=None):
            code, out = self.run_check()
        self.assertEqual(code, 2)
        self.assertIn("zstd", out)


if __name__ == "__main__":
    unittest.main()
