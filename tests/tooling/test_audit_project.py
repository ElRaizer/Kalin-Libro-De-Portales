import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools"))
from audit_project import analyze


class ProjectAuditTest(unittest.TestCase):
    def test_links_and_metadata(self):
        sources = {
            "scripts/room.gd": "class_name Room",
            "scripts/room.gd.uid": "uid://abc",
            "scripts/main.gd": 'var room: Room\nload("res://Arte/%s.svg" % word)',
            "scenes/game.tscn": '[gd_scene format=3]\n[ext_resource uid="uid://abc"]',
            "Arte/kay.svg": "art",
            "Arte/Kay.svg": "art",
            "docs/index.md": "[scene](../scenes/game.tscn)",
        }
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            for name, data in sources.items():
                (root / name).parent.mkdir(exist_ok=True)
                (root / name).write_text(data, encoding="utf8")
            result = analyze(root, sources)
            files = result["files"]
            self.assertEqual(files["scripts/room.gd"]["sidecars"], ["scripts/room.gd.uid"])
            self.assertEqual({r[2] for r in files["scripts/room.gd"]["references"]}, {"UID", "clase"})
            self.assertEqual(files["scenes/game.tscn"]["group"], "solo desarrollo")
            self.assertEqual(result["patterns"][0][-1], 2)
            self.assertEqual(len(result["case_collisions"]), 1)
            self.assertEqual(result["duplicates"], result["case_collisions"])
            for name, data in sources.items():
                self.assertEqual((root / name).read_text(encoding="utf8"), data)
