"""保険医療機関・保険薬局の所在地を geocoder で座標にする。都道府県と所在地の組ごとに 1 行。

一覧表の所在地は市区町村から始まるので、都道府県名を前に付けて検索する。
"""

import geocode
import pyarrow as pa
from kouseikyoku import PREFECTURES


def model(dbt, session):
    rows = dbt.ref("int_insured_institution_address").order("prefecture_code, address").fetchall()
    queries = [PREFECTURES[int(code) - 1] + address for code, address in rows]
    found = geocode.geocode(sorted(set(queries)))
    by_query = {r["address"]: r for r in found.to_pylist()}
    return pa.Table.from_pylist(
        [
            {
                "prefecture_code": code,
                "address": address,
                "latitude": by_query[q]["latitude"],
                "longitude": by_query[q]["longitude"],
                "match_level": by_query[q]["match_level"],
            }
            for (code, address), q in zip(rows, queries)
        ],
        schema=pa.schema(
            [
                ("prefecture_code", pa.string()),
                ("address", pa.string()),
                ("latitude", pa.float64()),
                ("longitude", pa.float64()),
                ("match_level", pa.string()),
            ]
        ),
    )
