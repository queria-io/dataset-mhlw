{# 型変換と座標クレンジング。
   - 自治体コードは 0 を足した 6 桁（"012000"）で入っているので、下 5 桁を管轄の自治体コードにする
   - 日付は「2023/02/21」の形。読めない値は NULL
   - 緯度経度は日本の bbox（緯度 20〜46 / 経度 122〜154）に収まる値だけを採る
   - 空文字と空白だけの値は NULL #}

with src as (
    select
        right(local_gov_code, 5) as jurisdiction_code,
        nullif(trim(facility_id), '') as facility_id,
        nullif(trim(jurisdiction_prefecture), '') as jurisdiction_prefecture,
        nullif(trim(jurisdiction_city), '') as jurisdiction_city,
        nullif(trim(name), '') as name,
        nullif(trim(name_kana), '') as name_kana,
        -- 「① 飲食店営業」の丸数字を外す
        nullif(trim(regexp_replace(business_type, '^[①-⑳㉑-㉟㊱-㊿]\s*', '')), '') as business_type,
        nullif(trim(business_form), '') as business_form,
        nullif(trim(address), '') as address,
        nullif(trim(building), '') as building,
        try_cast(latitude as double) as latitude_raw,
        try_cast(longitude as double) as longitude_raw,
        nullif(trim(phone), '') as phone,
        nullif(trim(corporate_name), '') as corporate_name,
        nullif(trim(corporate_number), '') as legal_entity_number,
        nullif(trim(corporate_address), '') as corporate_address,
        nullif(trim(permit_number), '') as permit_number,
        try_strptime(first_permit_date, '%Y/%m/%d')::date as first_permit_date,
        try_strptime(permit_date, '%Y/%m/%d')::date as permit_date,
        try_strptime(permit_start_date, '%Y/%m/%d')::date as permit_start_date,
        try_strptime(permit_expire_date, '%Y/%m/%d')::date as permit_expire_date,
        try_strptime(closed_date, '%Y/%m/%d')::date as closed_date,
        nullif(trim(application_type), '') as application_type,
        nullif(trim(permit_condition), '') as permit_condition,
        nullif(trim(note), '') as note,
        source_sha256
    from {{ ref('raw_food_permits') }}
)

select
    * exclude (latitude_raw, longitude_raw),
    case when latitude_raw between 20 and 46 and longitude_raw between 122 and 154 then latitude_raw end as latitude,
    case when latitude_raw between 20 and 46 and longitude_raw between 122 and 154 then longitude_raw end as longitude
from src
