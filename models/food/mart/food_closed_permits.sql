{# 廃業の届出があった許可・届出。配布元のファイルに載る廃業は直近 1 か月分だけなので、公開中の表の行に今回の分を足してためる。
   - 公開中の permits の廃業の行も足す。この表がまだ無いときと、前回この表に入らなかったときに拾える
   - 廃業の後に、今のファイルで営業中に戻った許可・届出（廃業の取り消し）は除く
   - 同じ廃業が重なれば、今回のファイルの行を採る。同じファイルでもう一度作っても行は増えない #}

{%- set columns = [
    'jurisdiction_code', 'jurisdiction_prefecture', 'jurisdiction_city', 'facility_id', 'name', 'name_kana',
    'business_type', 'business_form', 'application_type', 'address', 'building', 'latitude', 'longitude', 'geometry',
    'coordinates_source', 'geocoding_level', 'legal_entity_number', 'corporate_name', 'permit_number',
    'first_permit_date', 'permit_date', 'permit_start_date', 'permit_expire_date', 'closed_date',
] | join(', ') %}
{%- set published = load_relation(this) %}
{%- set permits = adapter.get_relation(database=this.database, schema=this.schema, identifier='permits') %}

with latest as (
    select * from {{ ref('int_food_permits') }}
),

closed as (
    select {{ columns }}, 1 as priority from latest where closed_date is not null
    {%- if permits %}
    union all by name
    select {{ columns }}, 2 as priority from {{ permits }} where closed_date is not null
    {%- endif %}
    {%- if published %}
    union all by name
    select {{ columns }}, 3 as priority from {{ published }}
    {%- endif %}
)

select {{ columns }}
from closed as c
where not exists (
    select 1 from latest as l
    where l.closed_date is null
        and l.jurisdiction_code = c.jurisdiction_code
        and l.facility_id = c.facility_id
        and l.business_type is not distinct from c.business_type
        and l.permit_number is not distinct from c.permit_number
)
qualify row_number() over (
    partition by jurisdiction_code, facility_id, business_type, permit_number, closed_date order by priority
) = 1
order by closed_date, jurisdiction_code, facility_id, business_type
