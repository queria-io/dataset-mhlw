{# 品目ごとの処方数量の全国の総計。1 行 = 年度 × 剤形の区分 × 外来・入院の別 × 医薬品コード #}

select *
from {{ ref('stg_drugs_prescriptions') }}
order by fiscal_year, price_listing_code, usage_category, care_setting, claim_drug_code
