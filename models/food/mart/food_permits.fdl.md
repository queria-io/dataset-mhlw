---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: food.permits
title:
  ja: 食品等営業許可・届出
  en: Food business permits and notifications
description:
  ja: '飲食店・菓子製造業・食肉販売業などの食品等営業許可と営業届出の一覧です。食品衛生申請等システムが自治体（都道府県と保健所を置く市・特別区）ごとに公開するオープンデータを、全国分まとめています。営業施設の名称・所在地・緯度経度・電話番号・法人番号・許可の期間・廃業年月日を持ちます。


    - 1 行は 1 件の許可か届出です。1 つの施設が複数の営業の種類の許可を持てば、その数だけ行があります。施設数は jurisdiction_code と
    facility_id の組で集計してください

    - 載るのは、システムで電子申請された許可・届出のうち、申請者が公開に同意したものだけです。紙の申請と、システムが始まった 2021 年 6 月より前の許可は、更新や新規の申請がシステムで出されるまで載りません。どこまで載っているかは自治体によって大きく違います

    - jurisdiction_prefecture・jurisdiction_city は許可を出した自治体の所在地で、施設の所在地ではありません。施設の場所は
    address と緯度経度を使ってください


    そのほかの注意は、このテーブルのガイドにあります。'
  en: 'A list of food business permits and notifications for restaurants, confectionery
    manufacturers, meat retailers, and other businesses. It combines the open data
    that the Food Sanitation Application System publishes for each local government
    (prefectures, and cities and special wards with a public health center) nationwide.
    It holds the name, address, coordinates, phone number, corporate number, permit
    period, and closure date of each business facility.


    - Each row is one permit or notification. A facility with permits for several
    business types has that many rows. Count facilities by the pair jurisdiction_code
    and facility_id

    - Only permits and notifications that were applied for electronically in the system
    and whose applicants agreed to publication are included. Paper applications and
    permits from before the system started in June 2021 are not included until a renewal
    or new application is submitted in the system. Coverage differs greatly by local
    government

    - jurisdiction_prefecture and jurisdiction_city are the location of the local
    government that issued the permit, not of the facility. Use address and the coordinates
    for the facility location


    Other notes are in the guide for this table.'
topics:
- 食品営業許可
- 飲食店
- 施設
- 保健所
- GIS
- 法人番号
sources:
- i2fas_opendata
primary_key:
- jurisdiction_code
- facility_id
- business_type
columns:
- name: jurisdiction_code
  title:
    ja: 管轄の自治体コード
    en: Local government code of jurisdiction
  description:
    ja: 許可・届出を受けた自治体（都道府県と保健所を置く市・特別区）のコード（5 桁）。都道府県は「12000」のように下 3 桁が 000
    en: Code (5 digits) of the local government (prefecture, or city or special ward
      with a public health center) that received the permit application or notification.
      Prefectures have 000 as the last 3 digits, such as "12000"
- name: jurisdiction_prefecture
  title:
    ja: 管轄の都道府県名
    en: Name of prefecture under jurisdiction
- name: jurisdiction_city
  title:
    ja: 管轄の市区町村名
    en: Name of municipality under jurisdiction
  description:
    ja: 許可を出した自治体の所在地の市区町村。施設の所在地ではない
    en: Municipality where the local government that granted the permit is located.
      Not the location of the facility
- name: facility_id
  title:
    ja: 施設の行番号
    en: Facility row number
  description:
    ja: 食品衛生申請等システムの営業施設の番号。同じ施設の許可・届出の行は同じ値になる
    en: Number of the business facility in the Food Sanitation Application System.
      Permit and notification rows of the same facility have the same value
- name: name
  title:
    ja: 営業施設の名称
    en: Name of business facility
  description:
    ja: 営業施設の名称、屋号または商号
    en: Name, trade name, or business name of the business facility
- name: name_kana
  title:
    ja: 営業施設の名称（フリガナ）
    en: Name of business facility (furigana)
- name: business_type
  title:
    ja: 営業の種類
    en: Type of business
  description:
    ja: 食品衛生法の営業の種類（飲食店営業、菓子製造業、そうざい製造業、コンビニエンスストアなど）。元の丸数字は外している
    en: Type of business under the Food Sanitation Act (restaurant business, confectionery
      manufacturing, side dish manufacturing, convenience stores, etc.). The original
      circled numbers are removed
  dimension: categorical
- name: business_form
  title:
    ja: 業態
    en: Business type
  description:
    ja: 飲食店営業などの業態（一般食堂、すし屋、喫茶店など）。書いていない行が多い
    en: Business format of restaurant businesses, etc. (general restaurant, sushi
      restaurant, coffee shop, etc.). Many rows do not state it
  dimension: categorical
- name: application_type
  title:
    ja: 申請区分
    en: Application category
  description:
    ja: 許可 / 届出
    en: Permit / notification
  dimension: categorical
- name: address
  title:
    ja: 営業施設の所在地
    en: Location of business facility
- name: building
  title:
    ja: 営業施設の方書
    en: Address supplement of business facility
  description:
    ja: 建物名・部屋番号など
    en: Building name, room number, etc.
- name: latitude
  title:
    ja: 緯度
    en: Latitude
- name: longitude
  title:
    ja: 経度
    en: Longitude
- name: geometry
  title:
    ja: ジオメトリ
    en: Geometry
  description:
    ja: 緯度経度が有効な施設の位置（POINT）
    en: Location of the facility with valid latitude and longitude (POINT)
- name: coordinates_source
  title:
    ja: 緯度経度の出典
    en: Source of latitude and longitude
  description:
    ja: source は配布元の値、geocoder は所在地（address）を Queria の geocoder で検索した値。緯度経度が無ければ NULL
    en: source is the distributor's value, geocoder is the value obtained by searching
      the location (address) with the Queria geocoder. NULL if there is no latitude/longitude
- name: geocoding_level
  title:
    ja: geocoder の一致の細かさ
    en: Geocoder match granularity
  description:
    ja: geocoder で検索した行だけ。prefecture（都道府県）・city（市区町村）・larger_section_town（大字・町）とそれより細かい段階。prefecture
      と city の行は緯度経度を入れない
    en: Only for rows searched with the geocoder. prefecture, city (municipality),
      larger_section_town (oaza/town) and finer levels. Latitude and longitude are
      not filled in for prefecture and city rows
- name: phone
  title:
    ja: 電話番号
    en: Phone number
- name: legal_entity_number
  title:
    ja: 法人番号
    en: Corporate number
  description:
    ja: 申請者が法人のときの法人番号（13 桁）
    en: Corporate number (13 digits) when the applicant is a corporation
  entity: jp.legal_entity
- name: corporate_name
  title:
    ja: 法人名
    en: Corporation name
- name: corporate_address
  title:
    ja: 法人の住所
    en: Corporation address
- name: permit_number
  title:
    ja: 許可番号
    en: Permit number
  description:
    ja: 届出の行は NULL
    en: NULL for notification rows
- name: first_permit_date
  title:
    ja: 初回の許可年月日
    en: Date of initial permit
- name: permit_date
  title:
    ja: 許可年月日
    en: Permit date
- name: permit_start_date
  title:
    ja: 許可の開始日
    en: Permit start date
- name: permit_expire_date
  title:
    ja: 許可の満了日
    en: Permit expiry date
- name: closed_date
  title:
    ja: 廃業年月日
    en: Date of business discontinuation
  description:
    ja: 届け出られた廃業の日。直近 1 か月分だけが載る。前の月までの廃業は food.closed_permits にある。廃業していなければ NULL
    en: Date of business closure as notified. Only the last 1 month is listed. Closures
      up to the previous month are in food.closed_permits. NULL if not closed
- name: permit_condition
  title:
    ja: 許可条件
    en: Permit conditions
- name: note
  title:
    ja: 備考
    en: Remarks
- name: source_sha256
  title:
    ja: 取得ファイルの SHA-256
    en: SHA-256 of the retrieved file
  description:
    ja: この行を読んだファイルの SHA-256。food_source_files の sha256 と同じ値
    en: SHA-256 of the file from which this row was read. Same value as sha256 in
      food_source_files
---
# 食品等営業許可・届出

飲食店・菓子製造業・食肉販売業などの食品等営業許可と営業届出の一覧です。食品衛生申請等システムが自治体（都道府県と保健所を置く市・特別区）ごとに公開するオープンデータを、全国分まとめています。営業施設の名称・所在地・緯度経度・電話番号・法人番号・許可の期間・廃業年月日を持ちます。

- 1 行は 1 件の許可か届出です。1 つの施設が複数の営業の種類の許可を持てば、その数だけ行があります。施設数は jurisdiction_code と facility_id の組で集計してください
- 載るのは、システムで電子申請された許可・届出のうち、申請者が公開に同意したものだけです。紙の申請と、システムが始まった 2021 年 6 月より前の許可は、更新や新規の申請がシステムで出されるまで載りません。どこまで載っているかは自治体によって大きく違います
- jurisdiction_prefecture・jurisdiction_city は許可を出した自治体の所在地で、施設の所在地ではありません。施設の場所は address と緯度経度を使ってください
- 配布元に緯度経度が無い行は、所在地を Queria の geocoder で検索した座標で埋めています（coordinates_source が geocoder）。町字まで一致しなかった行と、日本国外の誤登録の緯度経度は NULL です
- 毎月 15 日に前月末時点のファイルに差し替わります
