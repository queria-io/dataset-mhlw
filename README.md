# 厚生労働省

厚生労働省が公開するオープンデータのうち、全国の保険医療機関・保険薬局（医療機関コード）、医療機関・薬局の所在地と診療科、介護・障害福祉サービス事業所、特定健診の検査値の分布（NDB）、市区町村別の自殺者数、DPC 調査に参加した病院の MDC 別の退院患者数、ハローワーク（公共職業安定所）の所在地と管轄区域、医薬品の薬価と処方数量を、SQL で検索・集計できるテーブルにしたデータセットです。事業所は市区町村コードで local_government_code・address_br と、法人番号で houjin_bangou と結合できます。

## 会議の資料（councils）

「[審議会・研究会等](https://www.mhlw.go.jp/stf/shingi/indexshingi.html)」の一覧にある会議の資料（PDF）を収録しています。会議のページに載っている回が対象で、「過去の開催状況」などの別のページに移った回は含みません。

| テーブル | 内容 |
| --- | --- |
| `councils.materials` | 1 行が 1 つの PDF の URL。会議・回・開催日・題名・作成者の区分 |
| `councils.pages` | 1 行が 1 ページ。府省が作った資料の文字起こし |

- 府省が作った資料は、PDF の原本をアセットとして保存しています（`councils.materials` の `asset_sha256`）。企業・団体・有識者が出した資料と、作成者が分からない資料は、題名とリンクだけを持ちます
- 文字の入っていないページは、国立国会図書館の [NDLOCR-Lite](https://github.com/ndl-lab/ndlocr-lite)（CC BY 4.0）で読んでいます（`councils.pages` の `transcription` が `ocr`）
- 取り込みは dataset-shared の `council_materials.py` で行います。1 秒に 1 回の頻度で、新しい開催日の資料から取得します

「人口減少」を含むページを新しい順に並べる:

```sql
SELECT m.council, m.meeting_date, m.title, p.page, m.url || '#page=' || p.page AS page_url
FROM mhlw.councils.pages AS p
JOIN mhlw.councils.materials AS m USING (sha256)
WHERE p.text LIKE '%人口減少%'
ORDER BY m.meeting_date DESC NULLS LAST
LIMIT 20;
```

## 白書（white_papers）

2021 年（令和3年版）からの厚生労働白書・労働経済白書・過労死等防止対策白書の PDF を収録しています。

| テーブル | 内容 |
| --- | --- |
| `white_papers.documents` | 1 行が 1 つの PDF の URL。白書の名前・年版・題名・原本 |
| `white_papers.pages` | 1 行が 1 ページの文字起こし |

- PDF の原本をアセットとして保存しています（`asset_sha256`）。図表には厚生労働省以外の著作物が含まれることがあります
- 文字の入っていないページは、国立国会図書館の [NDLOCR-Lite](https://github.com/ndl-lab/ndlocr-lite)（CC BY 4.0）で読んでいます（`transcription` が `ocr`）
- 府省のサイトに PDF が載っている年版だけを収録しています。国立国会図書館のアーカイブに移った年版は含みません
- 取り込みは dataset-shared の `white_papers.py` で行います。1 秒に 1 回の頻度で、新しい年版から取得します

## 出典と利用条件

| 原典 | スキーマ |
| --- | --- |
| 地方厚生局「コード内容別医療機関一覧表」（[北海道](https://kouseikyoku.mhlw.go.jp/hokkaido/gyomu/gyomu/hoken_kikan/code_ichiran.html)・[東北](https://kouseikyoku.mhlw.go.jp/tohoku/gyomu/gyomu/hoken_kikan/itiran.html)・[関東信越](https://kouseikyoku.mhlw.go.jp/kantoshinetsu/chousa/shitei.html)・[東海北陸](https://kouseikyoku.mhlw.go.jp/tokaihokuriku/newpage_00287.html)・[近畿](https://kouseikyoku.mhlw.go.jp/kinki/tyousa/shinkishitei.html)・[中国四国](https://kouseikyoku.mhlw.go.jp/chugokushikoku/chousaka/iryoukikanshitei.html)・[四国](https://kouseikyoku.mhlw.go.jp/shikoku/gyomu/gyomu/hoken_kikan/shitei/index.html)・[九州](https://kouseikyoku.mhlw.go.jp/kyushu/gyomu/gyomu/hoken_kikan/index_00006.html)） | `health_insurance` |
| [医療情報ネット オープンデータ](https://www.mhlw.go.jp/stf/seisakunitsuite/bunya/kenkou_iryou/iryou/newpage_43373.html) | `medical_facilities` |
| [介護サービス情報公表システム オープンデータ](https://www.mhlw.go.jp/stf/kaigo-kouhyou_opendata.html) | `long_term_care` |
| [障害福祉サービス等情報公表システム オープンデータ（WAM NET 配信）](https://www.wam.go.jp/content/wamnet/pcpub/top/sfkopendata/) | `disability_welfare` |
| [NDB オープンデータ](https://www.mhlw.go.jp/stf/seisakunitsuite/bunya/0000177182.html) | `health_checkups` |
| [薬価基準収載品目リスト](https://www.mhlw.go.jp/stf/seisakunitsuite/bunya/0000078916.html)、[第 11 回 NDB オープンデータ 処方薬](https://www.mhlw.go.jp/stf/seisakunitsuite/bunya/0000177221_00017.html) | `drugs` |
| [地域における自殺の基礎資料](https://www.mhlw.go.jp/stf/seisakunitsuite/bunya/0000140901.html) | `suicide` |
| [DPC 導入の影響評価に係る調査「退院患者調査」の結果報告](https://www.mhlw.go.jp/stf/shingi2/newpage_00137.html) | `hospital_discharges` |
| [都道府県労働局（労働基準監督署、公共職業安定所）所在地一覧](https://www.mhlw.go.jp/kouseiroudoushou/shozaiannai/roudoukyoku/index.html) | `public_employment` |

- いずれも厚生労働省が公開するデータを加工して作成したものです
- 厚生労働省ホームページ利用規約に基づく公共データ利用規約（第1.0版、PDL1.0）およびクリエイティブ・コモンズ表示 4.0（CC BY 4.0）に従います
- 障害福祉サービス等情報公表システムのオープンデータは、官民データ活用推進基本法に基づき営利・非営利を問わず二次利用できます
- いずれも出典を表示すれば商用利用・再配布ができます

## テーブル

| テーブル | 内容 |
| --- | --- |
| `health_insurance.insured_institutions` | 全国の保険医療機関・保険薬局。1 行が 1 医療機関コード |
| `health_insurance.insured_institutions_history` | 医療機関コードの履歴。1 行が 1 コードの名称と指定年月日が同じだった期間 |
| `medical_facilities.facilities` | 医療情報ネットの病院・診療所・歯科診療所・助産所・薬局。1 行が 1 施設 |
| `medical_facilities.specialities` | 医療情報ネットの診療科。1 行が施設 × 診療科 |
| `medical_facilities.source_files` | 医療情報ネットから取得したファイル。1 行が 1 ファイル |
| `public_employment.offices` | ハローワークの所在地。1 行が所在地一覧の 1 行（本所・出張所・分室・庁舎・プラザなど） |
| `public_employment.jurisdictions` | ハローワークの管轄区域。1 行が 1 安定所 |
| `public_employment.jurisdiction_areas` | 管轄区域を項目ごとに分けたもの。1 行が安定所 × 項目 |
| `long_term_care.establishments` | 全国の介護サービス事業所。1 行が事業所 × サービス種類 |
| `long_term_care.source_files` | 介護サービス情報公表システムから取得したファイル。1 行が 1 ファイル |
| `disability_welfare.establishments` | 全国の障害福祉サービス等事業所。1 行が事業所 × サービス種類 |
| `disability_welfare.source_files` | 障害福祉サービス等情報公表システムから取得したファイル。1 行が 1 ファイル |
| `health_checkups.checkup_results_by_prefecture` | 特定健診の検査値の分布。検査項目 × 都道府県 × 検査値階層 × 性 × 年齢階級ごとの受診者数 |
| `suicide.suicides_by_city_annual` | 市区町村別・年別の自殺者数。年 × 集計地 × 市区町村 × 性 × 属性区分 × 区分 |
| `suicide.suicides_by_city_monthly` | 市区町村別・月別の自殺者数。年月 × 集計地 × 市区町村 × 性 × 年齢階級 |
| `hospital_discharges.hospitals` | DPC 退院患者調査に参加した病院の施設概要。1 行が年度 × 病院 |
| `hospital_discharges.discharges_by_hospital` | 病院別の退院患者数。年度 × 病院 × MDC（主要診断群）× 手術の有無 |
| `drugs.price_list` | 薬価基準に収載されている医薬品の成分・メーカー・薬価。1 行が 1 品目 |
| `drugs.prescriptions` | 品目別の処方数量（全国）。1 行が剤形の区分 × 外来・入院の別 × 品目 |
| `drugs.prescriptions_by_prefecture` | 品目別・都道府県別の処方数量 |
| `drugs.prescriptions_by_sex_and_age` | 品目別・性・年齢階級別の処方数量 |
| `drugs.source_files` | 医薬品のデータとして取得したファイル。1 行が 1 ファイル |

## 使い方

日野市の訪問介護の事業所を数える（同じ事業所が複数のサービスで行を持つので、事業所番号の重複を除きます）:

```sql
SELECT count(DISTINCT establishment_number) AS establishments
FROM mhlw.long_term_care.establishments
WHERE city_code = '13212' AND service_type = '訪問介護';
```

東京都の 2024 年の自殺者数（住居地）を出す（区の行を除いて足します）:

```sql
SELECT sum(count) AS suicides
FROM mhlw.suicide.suicides_by_city_annual
WHERE year = 2024 AND location_basis = '住居地' AND sex = '総数'
  AND attribute = '総数' AND prefecture_code = '13' AND area_level <> '区';
```

2023 年度に循環器系疾患（MDC 05）で手術を受けて退院した患者の数を、都道府県ごとに出す:

```sql
SELECT h.prefecture_code, sum(m.patients) AS patients
FROM mhlw.hospital_discharges.discharges_by_hospital AS m
JOIN mhlw.hospital_discharges.hospitals AS h
  ON m.fiscal_year = h.fiscal_year
 AND m.notification_number = h.notification_number
 AND m.serial_number IS NOT DISTINCT FROM h.serial_number
WHERE m.fiscal_year = 2023 AND m.major_diagnostic_category_code = '05' AND m.has_surgery
GROUP BY ALL
ORDER BY patients DESC;
```

糖尿病の薬（薬効分類 396）で、薬局で調剤された数量の多い成分を出す（単位が錠の品目だけを足します）:

```sql
SELECT l.ingredient_name, sum(p.quantity) AS tablets
FROM mhlw.drugs.prescriptions AS p
JOIN mhlw.drugs.price_list AS l USING (price_listing_code)
WHERE p.therapeutic_category_code = '396' AND p.care_setting = '外来(院外)' AND p.unit = '錠'
GROUP BY ALL
ORDER BY tablets DESC
LIMIT 10;
```

医療機関コード 0110112489 の医療機関を引く:

```sql
SELECT name, postal_code, address, phone, institution_type, general_beds
FROM mhlw.health_insurance.insured_institutions
WHERE medical_institution_code = '0110112489';
```

市区町村ごとに内科のある診療所を数える:

```sql
SELECT f.city_code, count(*) AS clinics
FROM mhlw.medical_facilities.facilities AS f
WHERE f.facility_type = '診療所'
  AND EXISTS (
    SELECT 1 FROM mhlw.medical_facilities.specialities AS s
    WHERE s.id = f.id AND s.speciality_name = '内科'
  )
GROUP BY ALL
ORDER BY clinics DESC;
```

## 保険医療機関・保険薬局（health_insurance）

地方厚生局が毎月公開する「コード内容別医療機関一覧表」を 8 局分まとめたものです。

| 列 | 内容 |
| --- | --- |
| `medical_institution_code` | 医療機関コード（10 桁 = 都道府県 2 桁 + 点数表 1 桁 + 医療機関番号 7 桁）。点数表は 1 が医科、3 が歯科、4 が調剤 |
| `prefecture_code` | 都道府県コード（2 桁） |
| `fee_schedule` | 医科／歯科／薬局 |
| `institution_number` | 医療機関番号（7 桁） |
| `name` / `postal_code` / `address` / `phone` | 名称・郵便番号・所在地・電話番号 |
| `latitude` / `longitude` / `geometry` / `geocoding_level` | 所在地を Queria の geocoder で検索した座標と、一致の細かさ |
| `institution_type` / `categories` | 病院／診療所／薬局と、一覧表の種別の欄（特定機能・地域支援・療養病床 など） |
| `status` | 現存／休止／辞退 |
| `designated_on` / `designation_reason` / `designation_period_start` | 指定年月日・登録理由・現在の指定期間の始期 |
| `annex_institution_number` | 医科と歯科の両方の指定を受けた機関の、もう一方の医療機関番号 |
| `general_beds` ほか / `beds` | 種類ごとの病床数と、一覧表の病床の欄 |
| `departments` | 診療科（元データの略称のまま） |
| `full_time_doctors` ほか | 常勤・非常勤の医師・歯科医師・薬剤師の数 |
| `as_of` / `bureau` | 一覧表の時点と地方厚生局 |

- 開設者と管理者は個人の氏名を含むため収録していません
- 医科と歯科の両方の指定を受けた機関は、点数表ごとに 2 行あります
- 緯度経度は、都道府県名を付けた所在地を Queria の geocoder で検索した座標です。町字まで一致しなかった行は NULL です
- 番地まで一致しなかった行の緯度経度は、街区・丁目・大字などの点です（`geocoding_level`）。半径を決めて数えると、境目の施設の分だけ件数がずれることがあります
- 病院・診療所・薬局の件数を地域ごとに数えるときは、この表を使います。自由診療だけの施設は載りません
- 市区町村コードは持ちません
- 局によって一覧表の時点が 1 か月ずれることがあります

`insured_institutions` は最新の一覧だけを持ちます。過去の名称と、一覧から消えたコードは `insured_institutions_history` にあります。毎月の一覧を前の月と比べて作り、2026 年 11 月 1 日時点の一覧から収録しています。

| 列 | 内容 |
| --- | --- |
| `medical_institution_code` / `name` | 医療機関コードと、この期間の名称 |
| `designated_on` | 一覧表に書かれた指定年月日 |
| `listed_from` / `listed_to` | この名称と指定年月日で載り始めた一覧の時点と、載らなくなった一覧の時点（この日を含まない）。最新の一覧にあれば `listed_to` は NULL |
| `successor_medical_institution_code` | 引き継いだとみられる医療機関コード |

- `listed_from` と `listed_to` は一覧の時点で、名称の変更や廃止があった日ではありません。その日は、1 つ前の一覧の時点からこの時点までの間です
- `successor_medical_institution_code` は推定です。コードが消えた一覧に初めて現れた、都道府県・点数表・電話番号が同じコードを入れ、1 対 1 に決まらないときは NULL にしています

2026 年 11 月から 12 月の間に一覧から消えたコードと、引き継いだとみられるコードを出す:

```sql
SELECT h.medical_institution_code, h.name, n.medical_institution_code AS successor, n.name AS successor_name
FROM mhlw.health_insurance.insured_institutions_history AS h
LEFT JOIN mhlw.health_insurance.insured_institutions AS n
  ON n.medical_institution_code = h.successor_medical_institution_code
WHERE h.listed_to = DATE '2026-12-01'
  AND h.medical_institution_code NOT IN (
    SELECT medical_institution_code FROM mhlw.health_insurance.insured_institutions
  );
```

## 医療情報ネット（medical_facilities）

医療情報ネット（ナビイ）のオープンデータです。半年ごと（6 月 1 日・12 月 1 日時点）に更新されます。

| 列 | 内容 |
| --- | --- |
| `id` | 医療情報ネットの施設の番号（医療機関コードではありません） |
| `facility_type` | 病院／診療所／歯科診療所／助産所／薬局 |
| `name` / `name_kana` / `short_name` / `name_en` | 名称 |
| `prefecture_code` / `city_code` / `local_government_code` | 都道府県コード・市区町村コード（5 桁）・全国地方公共団体コード（6 桁）。`local_government_code` / `address_br` と結合可 |
| `address` | 所在地 |
| `latitude` / `longitude` / `geometry` | 位置（欠測の 0.0 と国外の値は NULL） |
| `website_url` | ホームページ |
| `general_beds` ほか / `total_beds` | 病床数（病院と診療所） |
| `source_sha256` | この行を読んだファイルの SHA-256。`source_files` の `sha256` と結合すると、取得した URL と日時を確認できます |

- 医療機関などの報告をもとにした一覧で、載っていない施設や緯度経度の無い施設があり、その割合は都道府県で大きく違います。歯科診療所で緯度経度のある行は、2026 年 12 月 1 日時点で `insured_institutions` の現存する歯科の診療所に対して沖縄県 9%・京都府 29%・東京都 84% です。施設の件数を地域ごとに数えるときは `insured_institutions` を使います
- `specialities` は病院・診療所・歯科診療所の 施設 × 診療科 で、`id` で `facilities` と結合します。診療時間・休診日は収録していません

## ハローワーク（public_employment）

厚生労働省の「都道府県労働局所在地一覧」の公共職業安定所の表と管轄一覧表です。3 つのテーブルは
`prefecture_code`・`office_name`・`office_kind`（main=本所、branch=出張所、annex=分室）で結合します。

- `offices` は緯度経度を持ちません。`full_address` を Queria の `geocode()` に渡すと座標が得られます
- `jurisdiction_areas` は市区町村コードを持ちません。`name_only` が true の項目は市区町村・郡の名前だけなので、市区町村の一覧と名前で照合できます。`after_partial` が true の項目は「Xのうち」の後ろに続く町・字のことがあります
- 一覧の更新が遅れて、合併・改称の前の市町村名が残っていることがあります

```sql
-- 茨城県のハローワークの管轄（市区町村・郡の名前だけの項目）
SELECT a.office_name, a.city_and_county, o.full_address
FROM mhlw.public_employment.jurisdiction_areas AS a
JOIN mhlw.public_employment.offices AS o USING (prefecture_code, office_name, office_kind)
WHERE a.prefecture_code = '08' AND a.name_only AND NOT a.after_partial
ORDER BY a.office_name, a.item_order;
```

## 公表時点ごとの事業所と運営法人

- `long_term_care.establishment_operators` は 2025 年 12 月末からの介護サービスです。6 月末と 12 月末の原票を使います。
- `disability_welfare.establishment_operators` は 2025 年 9 月末からの障害福祉サービスです。3 月末と 9 月末の原票を使います。

各行は原票にある 1 事業所の 1 サービスです。`observed_on` は原票の基準日です。サービスの開始日や終了日、前後の期間の所属は分かりません。原票に行がなくても廃止とは限りません。既存の `establishments` とは取得対象が異なります。検証時の介護の固定ファイル名は 2025 年 12 月末を指し、障害福祉の既存表のサービス一覧には 2026 年 9 月末に追加されたコード 43 がありません。履歴表は掲載ページの各時点のリンクを使います。

[連続した観測を集計する SQL](scripts/operator_observations.sql) は、同じ運営法人を確認した最初と最後の基準日、確認回数、次の確認日を返します。半年おきの基準日が欠けた場合、番号が不明な行や複数の法人が混在する場合、運営法人が替わった場合は区切ります。確認が 1 回なら最初と最後の日付は同じです。次の確認日は最終基準日の半年後の月末で、運営の終了日ではありません。

介護には 3 文字目が A や B の事業所番号があります。文字列のまま扱ってください。[点検用 SQL](scripts/check_establishment_operators.sql) で基準日とサービス数、番号の空欄と想定外の形式、ハッシュの形式、履歴表の全列が一致する重複行の超過数、運営法人が複数の組を確認できます。

事業所番号の先頭のゼロを残し、制度ごとに基準日・サービス種類コード・事業所番号を組にして検索します。法人番号の桁数や検査用数字が合わない値は NULL にします。登記の有無は別途確認してください。同じ組に異なる法人番号がある場合も、候補を一つに絞らずに原票の URL と SHA-256 を残しています。

次の例では、同じ組に複数の法人番号がある件数を調べます。

```sql
SELECT observed_on, count(*) AS conflicting_keys
FROM (
    SELECT observed_on, service_code, establishment_number
    FROM mhlw.disability_welfare.establishment_operators
    GROUP BY observed_on, service_code, establishment_number
    HAVING count(DISTINCT legal_entity_number) > 1
)
GROUP BY observed_on
ORDER BY observed_on;
```

出典と加工内容

- 厚生労働省の[介護サービス情報公表システム](https://www.mhlw.go.jp/stf/kaigo-kouhyou_opendata.html)から抽出したデータを Queria が加工しました。[厚生労働省の利用規約](https://www.mhlw.go.jp/chosakuken/index.html)と [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.ja) が適用されます。
- [障害福祉サービス等情報公表システム](https://www.wam.go.jp/content/wamnet/pcpub/top/sfkopendata/)をもとに Queria が加工しました。[システムの利用規約](https://www.wam.go.jp/content/wamnet/pcpub/syogai/shofukupubsys/shofukupubsys02.html)と [PDL 1.0](https://www.digital.go.jp/resources/open_data/public_data_license_v1.0) が適用されます。
- 両方とも商用利用・加工・再配布ができます。再利用時には出典、加工内容、適用される利用条件を示してください。第三者の権利や個別の制限を確認し、加工結果を原典の提供者が作成したものと誤解させないでください。

## 介護サービス（long_term_care）

| 列 | 内容 |
| --- | --- |
| `establishment_number` | 介護保険事業所番号（10 桁） |
| `service_type` | サービスの種類（訪問介護・通所介護・介護老人福祉施設 など） |
| `name` / `name_kana` | 事業所名 |
| `local_government_code` | 全国地方公共団体コード（6 桁） |
| `prefecture_code` / `city_code` | 都道府県コード（2 桁）・市区町村コード（5 桁）。`local_government_code` / `address_br` と結合可 |
| `prefecture` / `city` / `address` | 所在地 |
| `latitude` / `longitude` / `geometry` | 位置（欠測・国外誤登録は NULL） |
| `legal_entity_number` / `corporate_name` | 法人番号（`houjin_bangou` と結合可）・法人名 |
| `capacity` | 定員 |
| `source_sha256` | この行を読んだファイルの SHA-256。`source_files` の `sha256` と結合すると、取得した URL と日時を確認できます |

- 事業所が同じでも、提供するサービス種類が異なると別の行になります
- 緯度経度は、元データに欠測（0.0）や日本国外の明らかな誤登録が混ざるため、日本の範囲内（緯度 20〜46、経度 122〜154）の値だけを採用し、それ以外は NULL にしています。地図に出すときは NULL を除いてください
- 2026 年 12 月 27 日に `long_term_care.establishments` の取り込みを修正しました。CSV を読む前に利用可能曜日特記事項の U+2028 で行を分けていたため、事業所番号 1290494013 の定員（24 人）など 5 列が NULL になり、事業所番号のない行が 1 行増えていました

## 障害福祉サービス（disability_welfare）

障害者総合支援法・児童福祉法に基づく障害福祉サービス等事業所（訪問系・日中活動系・施設系・訓練系・就労系・相談支援・障害児支援）を収録しています。

| 列 | 内容 |
| --- | --- |
| `establishment_number` | 障害福祉サービス等事業所番号 |
| `service_type` | サービス種別（居宅介護・生活介護・就労継続支援B型・放課後等デイサービス など） |
| `name` / `name_kana` | 事業所名 |
| `local_government_code` | 全国地方公共団体コード（5 桁） |
| `prefecture_code` / `city_code` | 都道府県コード（2 桁）・市区町村コード（5 桁）。`local_government_code` / `address_br` と結合可 |
| `designating_authority` | 指定機関名（指定した自治体） |
| `address_city` / `address_detail` | 所在地 |
| `latitude` / `longitude` / `geometry` | 位置（欠測・国外誤登録は NULL） |
| `legal_entity_number` / `corporate_name` | 法人番号（`houjin_bangou` と結合可）・法人名 |
| `capacity` | 定員（定員概念のないサービスは NULL） |
| `hours_weekday` / `hours_saturday` / `hours_sunday` / `hours_holiday` | 利用可能な時間帯 |
| `source_sha256` | この行を読んだファイルの SHA-256。`source_files` の `sha256` と結合すると、取得した URL と日時を確認できます |

- 事業所が同じでも、提供するサービス種類が異なると別の行になります。緯度経度の扱いは `long_term_care` と同じです
- `legal_entity_number` は、13 桁で検査用数字（1 桁目）が合う値だけです。障害福祉の 12 桁の値は会社法人等番号とみなし、先頭に検査用数字を付けた 13 桁が `houjin_bangou` にあれば、その 13 桁を入れています。配布元の値そのままは `reported_legal_entity_number` にあります
- 2026 年 12 月 27 日に `disability_welfare.establishments` の取り込みを修正しました。CSV を読む前に行を分けていたため、引用符で囲まれた事業所名の途中にある制御文字（U+001C）が 3 行で消えていました

## 特定健診（health_checkups）

NDB（ナショナルデータベース）オープンデータの特定健診の検査値です。値は各区分に該当する受診者数で、個人単位のデータではありません。

| 列 | 内容 |
| --- | --- |
| `fiscal_year` | 集計対象年度（西暦） |
| `test_item` | 検査項目（BMI・HbA1C・収縮期血圧・眼底検査（SCOTT分類） など 25 項目） |
| `unit` | 検査値階層の単位・注記（kg/㎡・mmHg・％※NGSP値 など）。分類項目は NULL |
| `prefecture_code` | 都道府県コード（2 桁）。`local_government_code` / `census` / `address_br` と結合可 |
| `prefecture` | 都道府県名。判別不可は「都道府県判別不可」（コードは NULL） |
| `sex` | 性（男／女） |
| `age_class` | 年齢階級（40〜74 歳を 5 歳刻み） |
| `value_class` | 検査値階層（数値範囲・眼底検査の分類・尿検査の判定・心電図の所見 など項目により異なる） |
| `count` | 当該区分に該当する受診者数。集計結果 10 未満の秘匿セルは NULL |

- 検査項目は BMI・腹囲・血圧（収縮期／拡張期）・血糖（HbA1C／空腹時／随時）・脂質（HDL／LDL／中性脂肪）・肝機能（GOT／GPT／γ-GT）・腎機能（血清クレアチニン／eGFR）・尿検査（尿糖／尿蛋白）・ヘモグロビン・心電図・眼底検査（各分類）の 25 項目です
- 検査値階層の表現は項目により異なるため、`value_class` は文字列で持っています
- 年齢階級は特定健診の対象年齢（40〜74 歳）です。性ごとの小計「中計」は収録していません
- 集計結果が 10 未満のセルは元データで秘匿されていて、`count` は NULL です

## 自殺統計（suicide）

警察庁の自殺統計を厚生労働省が市区町村別に再集計した資料の自殺日集計（A7 表・A8 表）を収録しています。`suicide.suicides_by_city_annual` は確定値の年計で、2022 年から 2025 年です。

| 列 | 内容 |
| --- | --- |
| `year` | 年（西暦・暦年）。自殺日で集計 |
| `location_basis` | 集計地。住居地（自殺者の住居があった市区町村）／発見地（自殺死体が発見された市区町村） |
| `prefecture_code` | 都道府県コード（2 桁） |
| `local_government_code` / `city_code` | 全国地方公共団体コード（6 桁）・市区町村コード（5 桁）。`local_government_code` / `address_br` と結合可 |
| `municipality` | 都道府県名を付けた市区町村名。政令指定都市の区は「札幌市中央区」、東京都の特別区は「東京都千代田区」の形 |
| `area_level` | 行の種別（市区町村／区／区不詳／市区町村不詳／都道府県不詳） |
| `sex` | 性（総数／男／女） |
| `attribute` / `category` | 属性区分（年齢階級、同居人の有無、職業、場所、手段、時間帯、曜日、原因・動機、自殺未遂歴）と、その中の区分 |
| `parent_category` | 内数の区分が属する上位の区分（職業のみ） |
| `count` | 自殺者数。秘匿された欄は NULL |

- 政令指定都市と東京都特別区は、市の行（`area_level` = 市区町村）と各区の行（区）の両方を持ちます。市の行は各区の和で、区が分からない人数（区不詳）を含みません。市の総数を出すときは、同じ市の区不詳の行を足してください
- 全国や都道府県の合計は、`area_level` = 区 の行を除いて足してください。こうして足した総数は、元資料の全国表の総数と各年で一致します
- 自殺者が 0 人の市区町村は行がありません
- 個人が識別されないよう秘匿処理があります。自殺者総数が 1 か 2 の自治体では職業・場所・手段・原因・動機・自殺未遂歴が公表されず、それ以外でも他の欄から 1 か 2 が逆算できる欄は公表されません。秘匿された欄の `count` は NULL で、0 ではありません
- 原因・動機は 1 人につき 4 つまで計上するため、区分の和は総数と一致しません
- 自殺死亡率は収録していません。率が必要なときは人口のテーブルと `city_code` で結合してください
- 2022 年 1 月に自殺統計原票が見直され、職業と原因・動機の区分が変わったため、それより前の年は収録していません

`suicide.suicides_by_city_monthly` は同じ資料の月次の自殺日集計です。2022 年 1 月から公表済みの最新月までを持ち、毎月更新します。列は `suicides_by_city_annual` に `month`（月）と `status`（確定値／暫定値）を加えたもので、`parent_category` はありません。

- 確定値が出た年は確定値、まだの年は暫定値です。厚生労働省は確定値の公表時に月次の資料も確定値に差し替えるので、このテーブルも次の更新で差し替わります
- 属性区分は総数と年齢階級だけです。ほかの属性区分は年計のテーブルにあります
- 12 か月を足した値は、年計のテーブルと全国で 0.1〜0.2% 異なります。年の値は年計のテーブルを使ってください
- 自殺者が 0 人の市区町村は行がありません。政令指定都市・特別区の行の扱いは年計のテーブルと同じです

直近 12 か月の自殺者数（住居地）を市区町村ごとに出す:

```sql
WITH latest AS (
  SELECT max(year * 12 + month - 1) AS ym FROM mhlw.suicide.suicides_by_city_monthly
)
SELECT city_code, municipality, sum(count) AS suicides
FROM mhlw.suicide.suicides_by_city_monthly, latest
WHERE location_basis = '住居地' AND sex = '総数' AND attribute = '総数'
  AND area_level = '市区町村'
  AND year * 12 + month - 1 > latest.ym - 12
GROUP BY ALL
ORDER BY suicides DESC;
```

## DPC 退院患者調査（hospital_discharges）

中医協 DPC 評価分科会の「DPC 導入の影響評価に係る調査『退院患者調査』」の結果報告から、施設概要表と参考資料「MDC 別医療機関別件数」を収録しています。平成 28 年度（2016 年度）から令和 5 年度（2023 年度）です。DPC 対象病院のほか、DPC 準備病院と、データを提出している出来高算定病院を含みます。

`hospital_discharges.hospitals`:

| 列 | 内容 |
| --- | --- |
| `fiscal_year` | 年度（西暦）。4 月から翌年 3 月までに退院した患者を集計 |
| `notification_number` | 当該年度の告示番号（5 桁） |
| `serial_number` | 前年度の告示番号。当該年度から参加した病院と、合併後の病院は NULL |
| `hospital_name` | 施設名 |
| `facility_group` | 施設類型（大学病院本院群／DPC特定病院群／DPC標準病院群／DPC準備病院／出来高算定病院。2017 年度までは DPC対象病院Ⅰ群・Ⅱ群・Ⅲ群） |
| `hospital_category` | DPC に参加した年度と参加の種別（例 平成15年度DPC参加病院） |
| `prefecture_code` / `city_code` / `local_government_code` | 所在地の都道府県コード・市区町村コード（5 桁）・全国地方公共団体コード（6 桁）。`local_government_code` / `address_br` と結合可 |
| `diagnosis_procedure_combination_beds` / `diagnosis_procedure_combination_basic_fee` / `diagnosis_procedure_combination_bed_ratio` | DPC 算定病床数・その入院基本料・病床総数に占める割合 |
| `rehabilitation_beds` / `community_care_beds` / `psychiatric_beds` / `long_term_care_beds` / `tuberculosis_beds` / `total_beds` | 回復期リハビリテーション病棟入院料等・地域包括ケア病棟入院料・精神・療養・結核の病床数と病床総数 |
| `months_submitted` | 当該年度にデータを提出した月の数 |

`hospital_discharges.discharges_by_hospital`:

| 列 | 内容 |
| --- | --- |
| `fiscal_year` / `notification_number` / `serial_number` | 年度と病院。`hospital_discharges.hospitals` と結合するキー |
| `major_diagnostic_category_code` / `major_diagnostic_category_name` | 主要診断群（MDC）の 2 桁のコード（01〜18）と名称 |
| `has_surgery` | 手術があった症例なら true。輸血関連の手技だけの症例は手術なし |
| `patients` | 退院または転棟した患者の数 |

- 施設類型は告示番号の先頭の桁で決まります（1 大学病院本院群、2 DPC 特定病院群、3 DPC 標準病院群、9 DPC 準備病院、0 出来高算定病院）。各年度の施設類型ごとの病院数は、元資料の集計条件に載る集計対象施設数と一致します
- DPC 準備病院と出来高算定病院の告示番号は、調査参加年度ごとの施設コード順で年度ごとに振り直されます。年度をまたいで同じ病院を追うときは `serial_number`（前年度の告示番号）でつないでください
- 年度の途中で合併した病院は、合併前と合併後の 2 行を持ち、告示番号が同じになることがあります。1 年度の中では `notification_number` と `serial_number` の組で一意です。`serial_number` は NULL を含むので、結合では `IS NOT DISTINCT FROM` で比べてください
- 症例数が 10 未満の組み合わせと 0 件の組み合わせは公表されていないため、`hospital_discharges.discharges_by_hospital` に行がありません
- 在院日数 1 日以下、24 時間以内の死亡、移植手術ありなど、元資料の集計条件に定める症例は分析対象から除かれています

## 計画・通知等（plans）

[行政事業レビュー見える化サイト](https://rssystem.go.jp)のレビューシート（政策・施策、法令等、2024 年度から）が「関係する計画・通知等」に挙げる URL のうち、厚生労働省のサイト（www.mhlw.go.jp）の PDF を取得し、ページごとの本文にしています。

| テーブル | 内容 |
| --- | --- |
| `plans.documents` | 1 行が 1 つの計画・通知等の PDF の URL。名前・sha256・ページ数・取得日時 |
| `plans.pages` | 1 行が 1 ページ。PDF から取り出して NFKC で正規化した本文 |

- 文字コードの対応表が無いフォントの文字は、Adobe-Japan1 の CID とみなして文字に戻しています（`cid_repaired_chars`）
- ほかのサイトの文書と HTML のページは入っていません。シートの URL のうち、取得できなかったもの（リンク切れなど）と開けない PDF も入っていません
- 全文検索の索引は持っていません。`plans.pages` の `text` を検索してください
- 取得と Parquet 化は dataset-shared の `review_plans.py` で行います。PDF は 1 秒に 1 回の頻度で取得します

## 更新

会議の資料と白書は毎日、ほかは毎月 25 日に取り込みます。自殺の月次の集計はこのとき最新の月が追加され、確定値が出た月は差し替わります。

```bash
git clone https://github.com/queria-io/dataset-shared.git shared  # 初回のみ。更新は git -C shared pull
uv sync
bash scripts/build.sh
```

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。

## 住所の座標変換に使う認証

main の Sync は GitHub OIDC で geocoder 専用の短期トークンを取得します。ローカルで座標を補うときだけ `QUERIA_API_KEY` を設定してください。
