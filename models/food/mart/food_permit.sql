{# 食品等営業許可・届出。1 行が 1 件の許可か届出（1 つの施設が複数の営業の種類の許可を持てば、その数だけ行がある）。 #}

{{ config(materialized='table', alias='permit') }}

select
    jurisdiction_code,
    jurisdiction_prefecture,
    jurisdiction_city,
    facility_id,
    name,
    name_kana,
    business_type,
    business_form,
    application_type,
    address,
    building,
    latitude,
    longitude,
    case when latitude is not null then st_point(longitude, latitude) end as geometry,
    phone,
    corporate_number,
    corporate_name,
    corporate_address,
    permit_number,
    first_permit_date,
    permit_date,
    permit_start_date,
    permit_expire_date,
    closed_date,
    permit_condition,
    note,
    source_sha256
from {{ ref('stg_food_permit') }}
order by jurisdiction_code, facility_id, business_type
