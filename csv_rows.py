"""CSV の見出しと各行の列数を検査する。"""

import csv
from collections.abc import Iterator
from typing import TextIO


def read_rows(
    stream: TextIO, filename: str, expected_columns: int | None = None
) -> tuple[list[str], Iterator[list[str]]]:
    """newline="" で開いた CSV の見出しとデータ行を返す。"""
    reader = csv.reader(stream)
    header = next(reader, None)
    if not header:
        raise ValueError(f"{filename}: CSV の見出しがありません")
    if expected_columns is not None and len(header) != expected_columns:
        raise ValueError(
            f"{filename}: 見出しは {expected_columns} 列の想定ですが {len(header)} 列です"
        )

    def rows() -> Iterator[list[str]]:
        for row in reader:
            if not row:
                continue
            if len(row) != len(header):
                raise ValueError(
                    f"{filename}: {reader.line_num} 行目は {len(row)} 列です（見出しは {len(header)} 列）"
                )
            yield row

    return header, rows()
