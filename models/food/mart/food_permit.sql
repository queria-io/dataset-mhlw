{# 食品等営業許可・届出。1 行が 1 件の許可か届出（1 つの施設が複数の営業の種類の許可を持てば、その数だけ行がある）。
   緯度経度は配布元の値。無い行は所在地を geocoder で引いた座標で埋める（coordinates_source）。 #}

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
    p.address,
    building,
    coalesce(p.latitude, g.latitude) as latitude,
    coalesce(p.longitude, g.longitude) as longitude,
    case when coalesce(p.latitude, g.latitude) is not null
        then st_point(coalesce(p.longitude, g.longitude), coalesce(p.latitude, g.latitude)) end as geometry,
    case when p.latitude is not null then 'source' when g.latitude is not null then 'geocoder' end as coordinates_source,
    g.geocoding_level,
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
from {{ ref('stg_food_permit') }} as p
-- 公開された緯度経度が無い行だけ、所在地を geocoder で引いた座標で埋める。町字より粗い一致は使わない
left join (
    select
        address,
        case when match_level not in ('prefecture', 'city') then latitude end as latitude,
        case when match_level not in ('prefecture', 'city') then longitude end as longitude,
        match_level as geocoding_level
    from {{ ref('int_food_geocode') }}
) as g on p.latitude is null and g.address = p.address
order by jurisdiction_code, facility_id, business_type
