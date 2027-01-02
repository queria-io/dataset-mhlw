import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import establishment_operators as ops
import kaigo
import shougai


class PublicationTests(unittest.TestCase):
    def test_care_publication_uses_heading_not_filename(self):
        html = "".join(
            f"<h3>{year}年{month}月末時点</h3>" + "".join(
                f'<a href="/content/12300000/{year}_{c}.csv">{c}_種別</a>'
                for c in kaigo.SERVICE_CODES
            )
            for year, month in [(2026, "６"), (2025, 12)]
        ).encode()
        links = ops.publications("long_term_care", html)
        self.assertTrue(links[202606, "120"].endswith("2026_120.csv"))
        with self.assertRaises(ValueError):
            ops.publications("long_term_care", html.replace(b"120_", b"", 1))

    def test_welfare_new_service_and_missing_period(self):
        def make(dates):
            return "".join(
                f'<a href="{shougai.ZIP_URL.format(period=d,code=c).removeprefix("https://www.wam.go.jp")}">'
                for d in dates for c in shougai.SERVICE_CODES + (["43"] if d >= 202609 else [])
            ).encode()

        links = ops.publications("disability_welfare", make([202509, 202603, 202609]))
        self.assertEqual(len(links), 88)
        with self.assertRaises(ValueError):
            ops.publications("disability_welfare", make([202509, 202609]))

    def test_empty_file_keeps_previous_output(self):
        with tempfile.TemporaryDirectory() as work:
            target = Path(work) / "long_term_care_establishment_operators.ndjson"
            target.write_text("previous")
            links = {(202606, "120"): "https://example.org/data.csv"}
            with patch.object(ops, "fetch", return_value=b""), patch.object(
                ops, "publications", return_value=links
            ), patch.object(ops, "fetch_file"), patch.object(ops, "records", return_value=[]):
                with self.assertRaises(ValueError):
                    ops.download("long_term_care", Path(work))
            self.assertEqual(target.read_text(), "previous")

    def test_header_mapping_and_leading_zero(self):
        with tempfile.TemporaryDirectory() as work:
            path = Path(work) / "input.csv"
            path.write_text(
                "法人番号,事業所番号,事業所名,住所,法人の名称,サービスの種類,電話番号\n"
                ",0012345678,○○,○○市,法人,介護,-\n"
            )
            row, = ops.records(path)
            self.assertEqual(row["establishment_number"], "0012345678")
            self.assertIsNone(row["reported_legal_entity_number"])
            self.assertNotIn("phone", row)
            path.write_text("法人番号,事業所番号\n")
            with self.assertRaises(ValueError):
                list(ops.records(path))
