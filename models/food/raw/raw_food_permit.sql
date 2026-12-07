{# 食品衛生申請等システムの食品等営業許可・届出のオープンデータの生データ。
   main.py が自治体ごとの CSV を .queria/food_business/<自治体コード>.csv に置く。列は CSV のままで、名前だけ英語にする。
   source_sha256 は読んだファイルの sha256（food_source_file）。 #}

{{ config(materialized='table') }}

with csv as (
    select *
    from read_csv(
        '.queria/food_business/*.csv',
        header = true,
        all_varchar = true,
        union_by_name = true,
        filename = true
    )
),

source as (
    select regexp_extract(url, 'param=(\d{5})_', 1) as jurisdiction_code, sha256
    from {{ ref('raw_food_source_file') }}
)

select
    c."自治体コード" as local_gov_code,
    c."行番号" as facility_id,
    c."都道府県名" as jurisdiction_prefecture,
    c."市区町村名" as jurisdiction_city,
    c."営業施設名称、屋号又は商号" as name,
    c."営業施設名称、屋号又は商号（フリガナ）" as name_kana,
    c."営業の種類" as business_type,
    c."業態" as business_form,
    c."営業施設所在地" as address,
    c."営業施設方書" as building,
    c."緯度" as latitude,
    c."経度" as longitude,
    c."営業施設電話番号" as phone,
    c."法人名" as corporate_name,
    c."法人番号" as corporate_number,
    c."法人住所" as corporate_address,
    c."許可番号" as permit_number,
    c."初回許可年月日" as first_permit_date,
    c."許可年月日" as permit_date,
    c."許可開始日" as permit_start_date,
    c."許可満了日" as permit_expire_date,
    c."廃業年月日" as closed_date,
    c."申請区分" as application_type,
    c."許可条件" as permit_condition,
    c."備考" as note,
    s.sha256 as source_sha256
from csv as c
left join source as s on s.jurisdiction_code = regexp_extract(c.filename, '(\d{5})\.csv$', 1)
