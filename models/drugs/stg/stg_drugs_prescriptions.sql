{# 型変換。後発品区分は 1 が後発品、0 がそれ以外。公表されていない数量（「-」）は NULL。 #}

select
    fiscal_year,
    usage_category,
    care_setting,
    claim_drug_code,
    price_listing_code,
    left(price_listing_code, 7) as ingredient_code,
    therapeutic_category_code,
    therapeutic_category_name,
    product_name,
    unit,
    cast(price as DECIMAL(12, 2)) as price,
    cast(is_generic as INTEGER) = 1 as is_generic,
    total_quantity as quantity,
    source_sha256
from {{ ref('raw_drugs_prescriptions') }}
