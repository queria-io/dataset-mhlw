{# 保険医療機関・保険薬局の所在地。都道府県と所在地の組ごとに 1 行。
   Python モデル（int_insured_institution_geocode）は ephemeral の stg を ref できないので、ここで受ける。 #}

{{ config(materialized='table') }}

select distinct prefecture_code, address
from {{ ref('stg_insured_institutions') }}
where address is not null and address <> ''
order by prefecture_code, address
