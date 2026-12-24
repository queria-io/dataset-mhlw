{# 食品等営業許可・届出。1 行が 1 件の許可か届出（1 つの施設が複数の営業の種類の許可を持てば、その数だけ行がある）。
   food_closed_permits は作り直す前のこの表から前月までの廃業を読むので、先に作る。 #}
-- depends_on: {{ ref('food_closed_permits') }}

select * from {{ ref('int_food_permits') }}
order by jurisdiction_code, facility_id, business_type
