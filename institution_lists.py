"""コード内容別医療機関一覧表の毎月の分を、取得したままの形で mhlw._source.institution_lists にためる。

地方厚生局は毎月、同じ場所の一覧を新しい月のものに差し替え、前の月の一覧を残さない局が多い。
health_insurance.insured_institutions は最新の一覧だけを持つので、過去の月の一覧はここにだけ残る。
insured_institutions_history は、この表の全部の月から毎回作り直す。

単位は 時点/都道府県コード/点数表（例 2026-12-01/13/歯科）。局や点数表によって一覧の時点がずれるので、
時点だけを単位にすると、一部だけが新しくなった回に前の月の残りが消える。
"""

import hashlib
import json
from collections import defaultdict
from pathlib import Path

import pyarrow as pa

from shared.ingest import ingest, write_rows

TABLE = "mhlw._source.institution_lists"
# 2026 年 11 月の一覧。この表を作る前に公開したバージョンのファイルから 1 度だけ取り込む。
# 所在地の先頭の郵便番号と医療機関番号に区切りの記号が無いほかは、取得したままの値と同じ
NOVEMBER_LIST = "2026-11-01"
NOVEMBER_URL = (
    "https://data.queria.io/datasets/queria/mhlw/tables/kouseikyoku/insured_institution__dbt_tmp/"
    "ducklake-01a22f1f-6c38-74c5-83b8-ade00ba6ff8e.parquet"
)
SCHEMA = pa.schema(
    [
        *((name, pa.string()) for name in (
            "as_of", "bureau", "medical_institution_code", "prefecture_code", "fee_schedule", "institution_number",
            "name", "address", "phone", "designated_on", "designation_reason", "designation_period_start",
            "annex_institution_number", "status",
        )),
        *((f"{time}_{role}", pa.int32()) for time in ("full_time", "part_time") for role in ("doctors", "dentists", "pharmacists")),
        ("beds", pa.list_(pa.struct([("kind", pa.string()), ("beds", pa.int32())]))),
        ("departments", pa.list_(pa.string())),
        ("categories", pa.list_(pa.string())),
    ]
)  # fmt: skip


def units(path: Path) -> dict[str, list[str]]:
    """kouseikyoku.py が書いた NDJSON の行を、単位ごとに分ける。"""
    found: dict[str, list[str]] = defaultdict(list)
    with path.open(encoding="utf-8") as lines:
        for line in lines:
            row = json.loads(line)
            found[f"{row['as_of']}/{row['prefecture_code']}/{row['fee_schedule']}"].append(line)
    return dict(sorted(found.items()))


def _write_november(out: Path) -> None:
    import duckdb
    import pyarrow.parquet as pq

    with duckdb.connect() as con:
        con.execute("INSTALL httpfs; LOAD httpfs")
        table = con.sql(
            f"SELECT {', '.join(SCHEMA.names)} FROM "
            "(SELECT * REPLACE ('〒' || coalesce(postal_code, '') || address AS address) FROM read_parquet(?))",
            params=[NOVEMBER_URL],
        ).to_arrow_table()
    pq.write_table(table.cast(SCHEMA), out / "rows.parquet", compression="zstd")


def store(path: Path) -> None:
    """path（kouseikyoku.py が書いた NDJSON）の一覧をためる。中身が前回と同じ単位は書き直さない。"""
    lists = units(path)

    def fetch(unit: str, out: Path) -> None:
        if unit == NOVEMBER_LIST:
            _write_november(out)
        else:
            write_rows(map(json.loads, lists[unit]), out, SCHEMA)

    versions = {unit: hashlib.sha256("".join(lines).encode()).hexdigest() for unit, lines in lists.items()}
    ingest(TABLE, {NOVEMBER_LIST: "published"} | versions, fetch, save_minutes=None, batch=len(versions) + 1)
