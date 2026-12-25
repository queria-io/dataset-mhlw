"""医療用医薬品の一覧（薬価基準収載品目リスト）と、処方された数量（NDB オープンデータ）の取得・整形。

- 薬価基準収載品目リスト: 保険診療で使える医薬品の品目・成分・メーカー・薬価。内用薬・注射薬・外用薬・
  歯科用薬剤の 4 つの Excel に分かれ、年に 10 回ほど差し替わる。掲載ページは薬価改定の年度ごとに変わるので、
  入口のページから今のページを見つける
- NDB オープンデータ「処方薬」: レセプトから集計した品目ごとの処方数量。都道府県別と性・年齢階級別の
  クロス集計表を、1 行 = 1 セルにする。公費レセプトを含む集計を使う。診療月別の表と、
  外来（院外）の内服薬を医科・歯科に分けた一部の品目だけの表は読まない

どちらの表も薬価基準収載医薬品コード（12 桁）を持ち、このコードで結合できる。
"""

import io
import re
import zipfile
from collections.abc import Iterator
from itertools import accumulate
from pathlib import Path
from urllib.parse import urljoin

import openpyxl
import pyarrow as pa
import pyarrow.parquet as pq

import source_file
from shared.fetch import fetch, fetch_file, replacing

PRICE_INDEX_URL = "https://www.mhlw.go.jp/stf/seisakunitsuite/bunya/0000078916.html"
NDB_PAGE_URL = "https://www.mhlw.go.jp/stf/seisakunitsuite/bunya/0000177221_00017.html"
# 第 11 回 NDB オープンデータ（2024 年度診療分）の処方薬、公費レセプトを含む集計
NDB_ZIP_URL = "https://www.mhlw.go.jp/content/12400000/001744600.zip"

_PRICE_FILES = {"01": "内用薬", "02": "注射薬", "03": "外用薬", "04": "歯科用薬剤"}
_PRICE_HEADER = [
    "区分", "薬価基準収載医薬品コード", "成分名", "規格", None, None, None, "品名", "メーカー名",
    "診療報酬において加算等の算定対象となる後発医薬品", "先発医薬品",
    "同一剤形・規格の後発医薬品がある先発医薬品", "薬価", "経過措置による使用期限", "備考",
]  # fmt: skip
_PRICE_COLUMNS = [
    "usage_category", "price_listing_code", "ingredient_name", "strength", "pharmacopoeia_mark", "narcotic_mark",
    "manufacturer_suffix_mark", "product_name", "manufacturer_name", "generic_mark", "originator_mark",
    "same_strength_generic_mark", "price", "transitional_expiry", "remarks",
]  # fmt: skip

_NDB_HEADER = [
    "薬効分類", "薬効分類名称", "医薬品コード", "医薬品名", "単位", "薬価基準収載医薬品コード", "薬価", "後発品区分",
    "総計(処方数量)",
]  # fmt: skip
_NDB_COLUMNS = [
    "therapeutic_category_code", "therapeutic_category_name", "claim_drug_code", "product_name", "unit",
    "price_listing_code", "price", "is_generic", "total_quantity",
]  # fmt: skip
_NDB_SETTINGS = {(dosage, setting) for dosage in ("内服薬", "外用薬", "注射薬", "歯科用薬剤")
                 for setting in ("外来(院内)", "外来(院外)", "入院")}  # fmt: skip
_DIMENSIONS = {"都道府県別": ("prefecture_code", "prefecture"), "性年齢別": ("sex", "age_class")}


def _text(value: object) -> str | None:
    """セルの文字列。空欄は None。"""
    return None if value is None or not str(value).strip() else str(value).strip()


def _header(row: tuple) -> list[str | None]:
    return [re.sub(r"\s", "", str(v)) if v is not None else None for v in row]


def _write(rows: list[dict], path: Path) -> int:
    if not rows:
        raise RuntimeError(f"{path.name}: 0 行")
    with replacing(path) as partial:
        pq.write_table(pa.Table.from_pylist(rows), partial, compression="zstd")
    return len(rows)


def price_page_url(html: str) -> str:
    """入口のページから、今の薬価基準収載品目リストの掲載ページの URL を返す（新しい薬価改定の年度のページ）。"""
    links = re.findall(r'href="([^"]+/topics/(\d{4}/\d{2})/tp\d{8}-01\.html)"[^>]*>薬価基準収載品目リスト', html)
    if not links:
        raise RuntimeError("薬価基準収載品目リスト: 掲載ページのリンクが見つからない")
    return max(links, key=lambda link: link[1])[0]


def price_files(html: str, page_url: str) -> dict[str, str]:
    """掲載ページから、区分 → Excel の URL を返す。同じ番号のリンクは最初の 1 つが今の表。"""
    links = re.findall(r'href="([^"]+/xls/tp\d{8}-01_(\d{2})\.xlsx)"', html)
    files = {_PRICE_FILES[number]: urljoin(page_url, url) for url, number in reversed(links) if number in _PRICE_FILES}
    if missing := set(_PRICE_FILES.values()) - set(files):
        raise RuntimeError(f"薬価基準収載品目リスト: Excel が無い: {sorted(missing)}")
    return files


def price_date(html: str) -> str:
    """掲載ページの題名の「令和8年12月15日適用」を ISO の日付にする。"""
    title = re.search(r"<title>(.*?)</title>", html, re.DOTALL)
    digits = title[1].translate(str.maketrans("０１２３４５６７８９", "0123456789")) if title else ""
    match = re.search(r"令和(\d+)年(\d+)月(\d+)日適用", digits)
    if not match:
        raise RuntimeError(f"薬価基準収載品目リスト: 適用日が読めない: {digits}")
    year, month, day = map(int, match.groups())
    return f"{2018 + year}-{month:02d}-{day:02d}"


def price_rows(content: bytes, category: str, common: dict) -> list[dict]:
    """品目リストの Excel 1 つを、品目ごとの行にする。"""
    sheet = openpyxl.load_workbook(io.BytesIO(content), read_only=True, data_only=True).worksheets[0]
    rows = sheet.iter_rows(values_only=True)
    header = _header(next(rows))[: len(_PRICE_HEADER)]
    if header != _PRICE_HEADER:
        raise RuntimeError(f"薬価基準収載品目リスト {category}: 見出しが変わった: {header}")
    items = [
        dict(zip(_PRICE_COLUMNS, map(_text, row))) | common for row in rows if len(row) > 1 and _text(row[1]) is not None
    ]
    if {item["usage_category"] for item in items} != {category}:
        raise RuntimeError(f"薬価基準収載品目リスト {category}: 別の区分の行がある")
    return items


def download_prices(work_dir: Path) -> tuple[list[dict], list[dict]]:
    """4 つの Excel を取得し、(品目の行, 取得したファイルの行) を返す。"""
    page_url = price_page_url(fetch(PRICE_INDEX_URL).decode("utf-8"))
    html = fetch(page_url).decode("cp932", errors="replace")
    listed_on = price_date(html)

    def one(category: str, url: str) -> tuple[list[dict], dict]:
        path = work_dir / url.rsplit("/", 1)[1]
        record = fetch_file(url, path) | {"page_url": page_url}
        common = {"effective_date": listed_on, "source_sha256": record["sha256"]}
        return price_rows(path.read_bytes(), category, common), record

    results = [one(category, url) for category, url in price_files(html, page_url).items()]
    return [row for rows, _ in results for row in rows], [record for _, record in results]


def _fill(values: tuple) -> list:
    """結合セルの空欄を、直前の値で埋める。"""
    return list(accumulate(values, lambda last, value: last if value is None else value))


def ndb_sheet(rows: Iterator[tuple], title: str, common: dict) -> Iterator[tuple[dict, list[tuple]]]:
    """1 シートを、(品目の列, [(見出し 1, 見出し 2, 数量)]) にする。数量は、公表されていない「-」を None にする。"""
    caption = next(rows)[0]
    period = re.search(r"診療年月：(\d{4})年04月～(\d{4})年03月", caption or "")
    usage, _, setting = title.partition(" ")
    setting = setting.replace(" ", "")
    if not period or (usage, setting) not in _NDB_SETTINGS:
        raise RuntimeError(f"NDB 処方薬: シートの見出しが変わった: {title} {caption}")
    next(rows)
    upper, lower = next(rows), next(rows)
    size = len(_NDB_COLUMNS)
    if _header(upper)[:size] != _NDB_HEADER:
        raise RuntimeError(f"NDB 処方薬 {title}: 列が変わった: {_header(upper)[:size]}")
    labels = list(zip(_fill(upper[size:]), lower[size:]))
    keys = common | {"fiscal_year": int(period[1]), "usage_category": usage, "care_setting": setting}

    def quantity(value: object) -> float | None:
        if value == "-":
            return None
        if isinstance(value, (int, float)):
            return float(value)
        raise RuntimeError(f"NDB 処方薬 {title}: 数量でない値: {value!r}")

    category: tuple = (None, None)
    for row in rows:
        if row[2] is None:
            continue
        category = row[:2] if row[0] is not None else category
        item = dict(zip(_NDB_COLUMNS, map(_text, (*category, *row[2 : size - 1])))) | keys
        yield item | {"total_quantity": quantity(row[size - 1])}, [
            (*label, quantity(value)) for label, value in zip(labels, row[size:])
        ]


def flatten_ndb(path: Path, out_dir: Path, common: dict) -> dict[str, int]:
    """処方薬の ZIP を、品目の表と、都道府県別・性年齢別の数量の表にする。表ごとの行数を返す。"""
    items: dict[str, list[dict]] = {name: [] for name in _DIMENSIONS}
    cells: dict[str, list[dict]] = {name: [] for name in _DIMENSIONS}
    with zipfile.ZipFile(path) as archive:
        for info in archive.infolist():
            name = info.filename
            dimension = next((d for d in _DIMENSIONS if d in name), None)
            by_provider = "【内服】" in name and re.search(r"_(医科|歯科)\(", name)
            if dimension is None or not name.endswith(".xlsx") or by_provider:
                continue
            book = openpyxl.load_workbook(io.BytesIO(archive.read(info)), read_only=True, data_only=True)
            columns = _DIMENSIONS[dimension]
            for sheet in book.worksheets:
                for item, values in ndb_sheet(sheet.iter_rows(values_only=True), sheet.title, common):
                    items[dimension].append(item)
                    key = {k: item[k] for k in ("fiscal_year", "usage_category", "care_setting", "claim_drug_code")}
                    cells[dimension].extend(
                        key | {columns[0]: first, columns[1]: second, "quantity": value} for first, second, value in values
                    )
    national = items["都道府県別"]
    keyed = [
        {(item["usage_category"], item["care_setting"], item["claim_drug_code"]): item for item in items[name]}
        for name in _DIMENSIONS
    ]
    if keyed[0] != keyed[1]:
        raise RuntimeError("NDB 処方薬: 都道府県別と性年齢別で、品目か総計が違う")
    return {
        "items": _write(national, out_dir / "drugs_prescriptions.parquet"),
        "prefecture": _write(cells["都道府県別"], out_dir / "drugs_prescriptions_by_prefecture.parquet"),
        "sex_and_age": _write(cells["性年齢別"], out_dir / "drugs_prescriptions_by_sex_and_age.parquet"),
    }


def download(out_dir: Path) -> dict[str, int]:
    """品目リストと処方数量を取得し、out_dir に Parquet を書く。表ごとの行数を返す。"""
    work_dir = out_dir / "drugs"
    work_dir.mkdir(parents=True, exist_ok=True)
    prices, records = download_prices(work_dir)
    ndb_path = work_dir / "ndb_prescriptions.zip"
    ndb = fetch_file(NDB_ZIP_URL, ndb_path) | {"page_url": NDB_PAGE_URL}
    source_file.write([*records, ndb], out_dir / "drugs_source_file.parquet")
    return {"prices": _write(prices, out_dir / "drugs_price_list.parquet")} | flatten_ndb(
        ndb_path, out_dir, {"source_sha256": ndb["sha256"]}
    )
