{# 全国の介護サービス事業所。緯度経度が有効な事業所には POINT ジオメトリを付与する。 #}

select
    establishment_number,
    service_type,
    name,
    name_kana,
    local_government_code,
    prefecture_code,
    city_code,
    prefecture,
    city,
    address,
    address_note,
    latitude,
    longitude,
    case
        when latitude is not null and longitude is not null
        then ST_Point(longitude, latitude)
    end as geometry,
    phone,
    fax,
    legal_entity_number,
    reported_legal_entity_number,
    corporate_name,
    capacity,
    available_days,
    available_days_note,
    website_url,
    shared_with_disability,
    meets_long_term_care_insurance_standard,
    meets_disability_welfare_standard,
    note,
    source_sha256
from {{ ref('stg_long_term_care_establishments') }}
