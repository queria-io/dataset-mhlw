{# 型変換と座標クレンジング。
   緯度経度は 0.0（欠測）や日本国外の明らかな誤登録値が混在しうるため、
   日本の bbox（緯度 20〜46 / 経度 122〜154）に収まる値のみ採用し、それ以外は NULL にする。
   都道府県コード又は市区町村コードは 5 桁の全国地方公共団体コード（チェックデジットなし）で、
   上 2 桁が都道府県コード。市区町村コードはそのまま 5 桁を用いる。 #}

with typed as (
    select
        local_gov_code as local_government_code,
        substr(local_gov_code, 1, 2) as prefecture_code,
        local_gov_code as city_code,
        system_no as system_number,
        designating_authority,
        corporate_name,
        corporate_name_kana,
        corporate_number as reported_legal_entity_number,
        {{ valid_legal_entity_number('corporate_number') }} as legal_entity_number,
        corporate_address_city,
        corporate_address_detail,
        corporate_phone,
        corporate_fax,
        corporate_url,
        service_type,
        name,
        name_kana,
        establishment_number,
        address_city,
        address_detail,
        phone,
        fax,
        url as website_url,
        try_cast(latitude as DOUBLE) as latitude_raw,
        try_cast(longitude as DOUBLE) as longitude_raw,
        hours_weekday,
        hours_saturday,
        hours_sunday,
        hours_holiday,
        closed_days,
        available_days_note,
        try_cast(capacity as INTEGER) as capacity,
        source_sha256
    from {{ ref('raw_disability_welfare_establishments') }}
)

select
    typed.* exclude (latitude_raw, longitude_raw, legal_entity_number),
    -- 12 桁の値は会社法人等番号とみなし、検査用数字を補った 13 桁が法人番号の台帳にあるときだけ法人番号にする
    coalesce(typed.legal_entity_number, registry.legal_entity_number) as legal_entity_number,
    case
        when latitude_raw between 20 and 46 and longitude_raw between 122 and 154
        then latitude_raw
    end as latitude,
    case
        when latitude_raw between 20 and 46 and longitude_raw between 122 and 154
        then longitude_raw
    end as longitude
from typed
left join houjin_bangou.legal_entities.legal_entity_numbers as registry
    on registry.legal_entity_number = {{ legal_entity_number_from_registration_number('typed.reported_legal_entity_number') }}
