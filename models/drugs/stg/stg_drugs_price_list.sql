{# 型変換。薬価基準収載医薬品コードは、1〜4 桁目が薬効分類、5〜7 桁目が投与経路と成分を表す。
   経過措置の期限は「R9.3.31まで」の形で、令和の年を西暦の日付にする。 #}

select
    price_listing_code,
    left(price_listing_code, 7) as ingredient_code,
    left(price_listing_code, 3) as therapeutic_category_code,
    usage_category,
    product_name,
    ingredient_name,
    strength,
    manufacturer_name,
    cast(price as DECIMAL(12, 2)) as price,
    originator_mark as originator_category,
    case generic_mark when '★' then '後発品（加算等の対象外）' else generic_mark end as generic_category,
    same_strength_generic_mark is not null as has_same_strength_generic,
    pharmacopoeia_mark is not null as is_in_pharmacopoeia,
    narcotic_mark is not null as is_narcotic,
    make_date(
        2018 + cast(regexp_extract(transitional_expiry, '^R(\d+)\.(\d+)\.(\d+)まで$', 1) as INTEGER),
        cast(regexp_extract(transitional_expiry, '^R(\d+)\.(\d+)\.(\d+)まで$', 2) as INTEGER),
        cast(regexp_extract(transitional_expiry, '^R(\d+)\.(\d+)\.(\d+)まで$', 3) as INTEGER)
    ) as transitional_expiry_date,
    remarks,
    cast(effective_date as DATE) as effective_date,
    source_sha256
from {{ ref('raw_drugs_price_list') }}
