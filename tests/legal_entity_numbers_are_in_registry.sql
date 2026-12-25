-- 事業所の法人番号は、法人番号の台帳 (houjin_bangou) にある
-- 台帳は検索対象除外の法人を含まないので、少数は警告にとどめる
{{ config(severity='error', warn_if='!= 0', error_if='> 120') }}
with numbers as (
    select 'disability_welfare' as source, legal_entity_number, corporate_name
    from {{ ref('disability_welfare_establishments') }}
    union
    select 'long_term_care', legal_entity_number, corporate_name
    from {{ ref('long_term_care_establishments') }}
)

select n.source, n.legal_entity_number, min(n.corporate_name) as corporate_name
from numbers as n
left join houjin_bangou.legal_entities.legal_entity_numbers as r
    on n.legal_entity_number = r.legal_entity_number
where n.legal_entity_number is not null
  and r.legal_entity_number is null
group by all
