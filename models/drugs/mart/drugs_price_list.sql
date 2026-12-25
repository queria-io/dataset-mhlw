{# 薬価基準に収載されている医薬品。1 行 = 1 品目。
   品目リストには薬効分類の名称が無いので、同じコードを使う NDB オープンデータの名称を付ける。 #}

with categories as (
    select distinct therapeutic_category_code, therapeutic_category_name
    from {{ ref('stg_drugs_prescriptions') }}
)

select
    p.price_listing_code,
    p.ingredient_code,
    p.therapeutic_category_code,
    c.therapeutic_category_name,
    p.* exclude (price_listing_code, ingredient_code, therapeutic_category_code)
from {{ ref('stg_drugs_price_list') }} as p
left join categories as c using (therapeutic_category_code)
order by p.price_listing_code
