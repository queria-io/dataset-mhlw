{# 年齢階級（「0～4歳」「100歳以上」）から下限と上限を取り出す。公表されていない数量（「-」）は NULL。 #}

select
    fiscal_year,
    usage_category,
    care_setting,
    claim_drug_code,
    sex,
    age_class,
    cast(regexp_extract(age_class, '^(\d+)', 1) as INTEGER) as age_lower,
    try_cast(regexp_extract(age_class, '～(\d+)歳$', 1) as INTEGER) as age_upper,
    quantity
from {{ ref('raw_drugs_prescriptions_by_sex_and_age') }}
