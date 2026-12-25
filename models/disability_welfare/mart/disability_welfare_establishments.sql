{# 全国の障害福祉サービス等事業所。緯度経度が有効な事業所には POINT ジオメトリを付与する。 #}

select
    establishment_number,
    service_type,
    name,
    name_kana,
    local_government_code,
    prefecture_code,
    city_code,
    designating_authority,
    address_city,
    address_detail,
    latitude,
    longitude,
    case
        when latitude is not null and longitude is not null
        then ST_Point(longitude, latitude)
    end as geometry,
    phone,
    fax,
    website_url,
    legal_entity_number,
    reported_legal_entity_number,
    corporate_name,
    corporate_name_kana,
    corporate_address_city,
    corporate_address_detail,
    capacity,
    hours_weekday,
    hours_saturday,
    hours_sunday,
    hours_holiday,
    closed_days,
    available_days_note,
    system_number,
    source_sha256
from {{ ref('stg_disability_welfare_establishments') }}
