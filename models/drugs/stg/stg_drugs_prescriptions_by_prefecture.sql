{# 公表されていない数量（「-」）は NULL。 #}

select
    fiscal_year,
    usage_category,
    care_setting,
    claim_drug_code,
    prefecture_code,
    prefecture,
    quantity
from {{ ref('raw_drugs_prescriptions_by_prefecture') }}
