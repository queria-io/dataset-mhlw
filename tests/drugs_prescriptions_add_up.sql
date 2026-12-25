-- 内訳がすべて公表されている品目では、都道府県別の合計も、性・年齢階級別の合計も、全国の総計と同じになる。
-- 結合で行が増減したときも、合計がずれるので見つかる
{% set keys = "fiscal_year, usage_category, care_setting, claim_drug_code" %}
{% for breakdown, cells in [("prefecture", 47), ("sex_and_age", 42)] %}
select '{{ breakdown }}' as breakdown, {{ keys }}
from {{ ref('drugs_prescriptions') }} as d
left join (
    select {{ keys }}, count(*) as cells, count(quantity) as published, sum(quantity) as total
    from {{ ref('drugs_prescriptions_by_' ~ breakdown) }}
    group by all
) as b using ({{ keys }})
where b.cells is distinct from {{ cells }}
    or (b.published = b.cells and abs(b.total - d.quantity) > greatest(1e-6 * d.quantity, 0.01))
    or b.total > d.quantity * (1 + 1e-6)
{% if not loop.last %}union all{% endif %}
{% endfor %}
