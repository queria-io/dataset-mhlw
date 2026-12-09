{# 医療情報ネットに載っている全国の病院・診療所・歯科診療所・助産所・薬局。1 行 = 1 施設。 #}

select
    id,
    facility_type,
    name,
    name_kana,
    short_name,
    short_name_kana,
    name_en,
    prefecture_code,
    city_code,
    {{ local_government_code('city_code') }} as local_government_code,
    address,
    latitude,
    longitude,
    case
        when latitude is not null and longitude is not null
        then ST_Point(longitude, latitude)
    end as geometry,
    website_url,
    general_beds,
    long_term_care_beds,
    long_term_care_medical_insurance_beds,
    long_term_care_insurance_beds,
    psychiatric_beds,
    tuberculosis_beds,
    infectious_beds,
    total_beds,
    as_of,
    source_sha256
from {{ ref('stg_facilities') }}
order by city_code, id
