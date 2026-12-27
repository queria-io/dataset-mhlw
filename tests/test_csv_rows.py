import csv
import io
import tempfile
import unittest
import zipfile
from pathlib import Path
from unittest.mock import patch

import iryo_joho_net
import kaigo
import shougai


class CsvRowsTest(unittest.TestCase):
    def read(self, module, header, rows, quoting=csv.QUOTE_ALL):
        buffer = io.StringIO(newline="")
        writer = csv.writer(buffer, quoting=quoting)
        writer.writerow(header)
        writer.writerows(rows)
        data = buffer.getvalue().encode("utf-8-sig")

        def fetch(url, path):
            if path.suffix == ".zip":
                with zipfile.ZipFile(path, "w") as archive:
                    archive.writestr("data.csv", data)
            else:
                path.write_bytes(data)
            return {}

        with (
            tempfile.TemporaryDirectory() as directory,
            patch.object(module, "fetch_file", fetch),
        ):
            work = Path(directory)
            if module is kaigo:
                return kaigo._fetch_rows("770", work)[0]
            if module is shougai:
                return shougai._fetch_rows("202609", "11", work)[0]
            return iryo_joho_net._read_csv("data.zip", work)[0]

    def test_embedded_breaks(self):
        for module in (kaigo, shougai, iryo_joho_net):
            header = list(getattr(module, "FIELDS", ["name", "capacity"]))
            for separator in ("\u2028", "\x1c", "\x85", "\n", "\r\n"):
                with self.subTest(module=module.__name__, separator=separator):
                    row = [""] * len(header)
                    row[header.index("name")] = f"東{separator}西"
                    row[header.index("capacity")] = "24"
                    rows = [row, ["次"] * len(header)]
                    expected = rows
                    if module is iryo_joho_net:
                        expected = [dict(zip(header, r, strict=True)) for r in rows]
                    self.assertEqual(self.read(module, header, rows), expected)

    def test_column_count(self):
        for module in (kaigo, shougai, iryo_joho_net):
            width = len(getattr(module, "FIELDS", ["name", "capacity"]))
            for size in (width - 1, width + 1):
                with (
                    self.subTest(module=module.__name__, size=size),
                    self.assertRaises(ValueError),
                ):
                    self.read(module, list(map(str, range(width))), [["値"] * size])

    def test_unquoted_line_separator_before_capacity(self):
        row = [""] * len(kaigo.FIELDS)
        row[kaigo.FIELDS.index("available_days_note")] = "注記\u2028"
        row[kaigo.FIELDS.index("capacity")] = "24"
        self.assertEqual(
            self.read(kaigo, kaigo.FIELDS, [row], csv.QUOTE_MINIMAL), [row]
        )

    def test_blank_lines(self):
        for module in (kaigo, shougai, iryo_joho_net):
            with self.subTest(module=module.__name__):
                header = list(getattr(module, "FIELDS", ["name", "capacity"]))
                row = ["値"] * len(header)
                expected = (
                    dict(zip(header, row, strict=True))
                    if module is iryo_joho_net
                    else row
                )
                self.assertEqual(
                    self.read(module, header, [row, [], row, []]), [expected, expected]
                )
