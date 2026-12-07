"""食品等営業許可・届出のオープンデータの取得。

食品衛生申請等システムの「食品衛生公開ページ」が、自治体（都道府県と保健所を置く市・特別区）ごとに
営業許可・届出の一覧を CSV（UTF-8、BOM 付き）で公開している。毎月 15 日に前月末時点のファイルに
差し替わる。載るのは、システムで電子申請された許可・届出のうち、申請者が公開に同意したものだけ。

- 自治体の一覧: 公開ページのメニュー「オープンデータ」の画面。自治体ごとのリンクの id が
  sidA_N<自治体コード 5 桁> になっている。画面はセッションで開くので、Cookie を持って
  トップページ → メニューの順に開く
- ファイル: page/opendatadownload.jsp?param=<自治体コード>_food_business_all.csv。セッションなしで取れる

CSV は .queria/food_business/<自治体コード>.csv にそのまま置き、dbt の raw が読む。
"""

import http.cookiejar
import logging
import re
import time
import urllib.parse
import urllib.request
from pathlib import Path

import source_file
from shared.fetch import fetch_file

logger = logging.getLogger("pipelines")

BASE_URL = "https://i2fas.mhlw.go.jp/faspub/"
PAGE_URL = BASE_URL + "IO_S010303.do"
FILE_URL = BASE_URL + "page/opendatadownload.jsp?param={code}_food_business_all.csv"
# 2026 年 11 月の時点で 157 自治体。大きく減ったら画面の作りが変わったとみて止める
MIN_JURISDICTIONS = 140

_SESSION = re.compile(r'name="_sessionId" value="([^"]+)"')
_JURISDICTION = re.compile(r'id="sidA_N(\d{5})"')


def jurisdiction_codes(retries: int = 3) -> list[str]:
    """オープンデータの画面から、ファイルのある自治体コードを返す。接続の失敗は間隔を延ばして取り直す。"""
    for attempt in range(retries + 1):
        try:
            return _jurisdiction_codes()
        except OSError as error:
            if attempt == retries:
                raise
            logger.warning("retry the open data page in %ds (%s)", 10 * 2**attempt, error)
            time.sleep(10 * 2**attempt)
    raise AssertionError("unreachable")


def _jurisdiction_codes() -> list[str]:
    opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
    with opener.open(PAGE_URL, timeout=60) as response:
        top = response.read().decode("utf-8")
    session = _SESSION.search(top)
    if session is None:
        raise SystemExit("food_business: the session id was not found on the top page")
    query = urllib.parse.urlencode(
        {
            "_sessionId": session.group(1),
            "method": "a_menu_o01Action",
            "_ActionHistoryList[0].action": "/IO_S010303",
        }
    )
    with opener.open(f"{PAGE_URL}?{query}", timeout=60) as response:
        page = response.read().decode("utf-8")
    codes = sorted(set(_JURISDICTION.findall(page)))
    if len(codes) < MIN_JURISDICTIONS:
        raise SystemExit(f"food_business: only {len(codes)} jurisdictions on the open data page")
    return codes


def download(directory: Path, source_file_path: Path) -> int:
    """全自治体の CSV を directory に取得し、source_file を書く。ファイル数を返す。"""
    directory.mkdir(parents=True, exist_ok=True)
    codes = jurisdiction_codes()
    sources = []
    for code in codes:
        path = directory / f"{code}.csv"
        sources.append(fetch_file(FILE_URL.format(code=code), path) | {"page_url": PAGE_URL})
    # 前回の実行で取った自治体のうち、一覧から消えたもののファイルは読まない
    for stale in set(directory.glob("*.csv")) - {directory / f"{c}.csv" for c in codes}:
        stale.unlink()
    source_file.write(sources, source_file_path)
    logger.info(f"  food_business: {len(codes)} files")
    return len(codes)
