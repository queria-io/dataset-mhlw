"""公表時点ごとの事業所と運営法人。継続期間や異動日は推測しない。"""

import calendar
import io
import json
import re
import tempfile
import unicodedata
import zipfile
from collections.abc import Iterator
from datetime import date
from pathlib import Path
from typing import TextIO

import kaigo
import shougai
from csv_rows import read_rows
from shared.fetch import fetch, fetch_file, replacing


def _dates(first: int, latest: int) -> list[int]:
    periods = []
    while first <= latest:
        periods.append(first)
        first += 6 if first % 100 <= 6 else 94
    return periods


def publications(schema: str, html: bytes) -> dict[tuple[int, str], str]:
    """掲載ページから時点とファイルを対応付ける。欠けた時点や種類があれば更新を止める。"""
    links = []
    if schema == "long_term_care":
        # 固定名の CSV は過去の時点を指す場合がある。掲載先の見出しで時点を決める。
        text = unicodedata.normalize("NFKC", html.decode("utf8"))
        for block in re.split(r"<h3\b", text)[1:]:
            label = re.search(r">(\d{4})年(\d+)月末時点</h3>", block)
            if not label:
                continue
            period = int(label[1]) * 100 + int(label[2])
            if period < 202512:
                continue
            for path, code in re.findall(r'href="(/content/12300000/[^"]+\.csv)">(\d+)_', block):
                links.append(((period, code), "https://www.mhlw.go.jp" + path))
        start, latest, codes = 202512, 202606, set(kaigo.SERVICE_CODES)
    elif schema == "disability_welfare":
        for path, ym, code in re.findall(
            r'href="(/content/files/pcpub/top/sfkopendata/(\d{6})/sfkopendata_\2_(\d+)\.zip)"',
            html.decode("ascii", errors="replace"),
        ):
            if int(ym) >= 202509:
                links.append(((int(ym), code), "https://www.wam.go.jp" + path))
        start, latest, codes = 202509, 202609, set(shougai.SERVICE_CODES)
    else:
        raise ValueError(schema)
    result = dict(links)
    if len(result) != len(links) or len(set(result.values())) != len(result):
        raise ValueError(f"{schema}: 重複した配布リンク")
    dates = {p for p, _ in result}
    if dates != set(_dates(start, max(dates | {latest}))):
        raise ValueError(f"{schema}: 公表時点を確認してください {sorted(dates)}")
    for period in sorted(dates):
        if schema == "disability_welfare" and period >= 202609:
            codes.add("43")
        found = {c for p, c in result if p == period}
        if found != codes:
            raise ValueError(f"{schema} {period}: サービス種類の差 {found ^ codes}")
    return result


def _records(stream: TextIO, filename: str, welfare: bool) -> Iterator[dict]:
    header, rows = read_rows(stream, filename)
    fields = {
        "establishment_number": "事業所番号",
        "name": "事業所の名称" if welfare else "事業所名",
        "service_type": "サービス種別" if welfare else "サービスの種類",
        "reported_legal_entity_number": "法人番号",
        "corporate_name": "法人の名称",
        "address": "事業所住所（市区町村）" if welfare else "住所",
    }
    if welfare:
        fields["detail"] = "事業所住所（番地以降）"
    if any(header.count(label) != 1 for label in fields.values()):
        raise ValueError(f"{filename}: 見出しを確認してください")
    indexes = {key: header.index(label) for key, label in fields.items()}
    for row in rows:
        if not any(row):
            continue
        values = {key: row[i].strip() for key, i in indexes.items()}
        values["address"] += values.pop("detail", "")
        yield {key: value or None for key, value in values.items()}


def records(path: Path) -> Iterator[dict]:
    if path.suffix == ".zip":
        with zipfile.ZipFile(path) as z:
            (member,) = [name for name in z.namelist() if name.lower().endswith(".csv")]
            with io.TextIOWrapper(z.open(member), encoding="utf-8-sig", newline="") as stream:
                yield from _records(stream, path.name, True)
    else:
        with path.open(encoding="utf-8-sig", newline="") as stream:
            yield from _records(stream, path.name, False)


def download(schema: str, directory: Path) -> int:
    url = kaigo.PAGE_URL if schema == "long_term_care" else shougai.INDEX_URL
    files = publications(schema, fetch(url) or b"")
    total = 0
    target = directory / f"{schema}_establishment_operators.ndjson"
    with replacing(target) as partial, partial.open("w", encoding="utf-8") as out:
        with tempfile.TemporaryDirectory(dir=directory) as work:
            for (period, code), url in sorted(files.items()):
                path = Path(work) / url.rsplit("/", 1)[1]
                source = fetch_file(url, path)
                year, month = divmod(period, 100)
                observed = date(year, month, calendar.monthrange(year, month)[1])
                before = total
                for row in records(path):
                    row.update(
                        observed_on=observed.isoformat(), service_code=code,
                        source_url=url, source_sha256=source["sha256"],
                    )
                    out.write(json.dumps(row, ensure_ascii=False) + "\n")
                    total += 1
                if before == total:
                    raise ValueError(f"{url}: データ行がありません")
                path.unlink()
    return total
