import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class BlueprintConsistencyTests(unittest.TestCase):
    def test_seeded_categories_are_complete_and_immutable(self):
        sql = (ROOT / "db" / "001_init_schema.sql").read_text(encoding="utf-8")
        seed_match = re.search(
            r"INSERT INTO asset_categories \(id, name\) VALUES\n(?P<body>.*?)\nON CONFLICT \(id\) DO NOTHING;",
            sql,
            re.S,
        )
        self.assertIsNotNone(seed_match, "Missing asset_categories seed block")
        body = seed_match.group("body")
        ids = [int(m.group(1)) for m in re.finditer(r"\((\d+),\s*'[^']+'\)", body)]

        expected_ids = {
            1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 14, 15, 16, 17, 19, 20, 21, 22,
            23, 24, 25, 26, 27, 28, 29, 30, 31, 33,
        }
        self.assertEqual(set(ids), expected_ids)
        self.assertEqual(len(ids), len(expected_ids))

    def test_openapi_contains_required_core_paths(self):
        openapi = (ROOT / "api" / "openapi.yaml").read_text(encoding="utf-8")
        required_paths = [
            "/categories:",
            "/manufacturers:",
            "/asset-types:",
            "/asset-types/{id}:",
            "/assets:",
            "/assets/{id}:",
            "/import/assets-csv:",
            "/export/assets-csv:",
        ]
        for path in required_paths:
            with self.subTest(path=path):
                self.assertIn(path, openapi)

    def test_documentation_keeps_csv_contract_notes(self):
        doc = (ROOT / "docs" / "implementation-fastapi-postgres.md").read_text(encoding="utf-8")
        self.assertIn("Template da 36 colonne", doc)
        self.assertIn("assets_WeekRate", doc)
        self.assertIn("Strategia default import: **patch**", doc)


if __name__ == "__main__":
    unittest.main()
