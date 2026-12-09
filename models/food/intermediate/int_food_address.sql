{# 緯度経度の無い許可・届出の所在地。所在地ごとに 1 行。
   Python モデル（int_food_geocode）は ephemeral の stg を ref できないので、ここで受ける。 #}

{{ config(materialized='table') }}

select distinct address
from {{ ref('stg_food_permits') }}
where latitude is null and address is not null
order by address
