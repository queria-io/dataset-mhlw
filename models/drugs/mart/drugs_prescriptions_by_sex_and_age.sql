{# 品目ごとの処方数量。1 行 = 年度 × 剤形の区分 × 外来・入院の別 × 医薬品コード × 性 × 年齢階級 #}

select
    q.fiscal_year,
    q.usage_category,
    q.care_setting,
    q.claim_drug_code,
    d.price_listing_code,
    d.ingredient_code,
    d.therapeutic_category_code,
    d.product_name,
    d.unit,
    q.sex,
    q.age_class,
    q.age_lower,
    q.age_upper,
    q.quantity
from {{ ref('stg_drugs_prescriptions_by_sex_and_age') }} as q
inner join {{ ref('stg_drugs_prescriptions') }} as d
    using (fiscal_year, usage_category, care_setting, claim_drug_code)
order by q.fiscal_year, d.price_listing_code, q.usage_category, q.care_setting, q.claim_drug_code, q.sex, q.age_lower
