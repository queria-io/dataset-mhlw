-- 基準日が半期ずつ連続し、同じ運営法人を確認できた組をまとめる。
-- 実際の運営期間、交代日、欠落中の所属を表すものではない。
with records as (
    select 'long_term_care' as system_name, * from mhlw.long_term_care.establishment_operators
    union all
    select 'disability_welfare', * from mhlw.disability_welfare.establishment_operators
), unambiguous as (
    select system_name, service_code, establishment_number, observed_on,
           min(legal_entity_number) as legal_entity_number
    from records
    group by system_name, service_code, establishment_number, observed_on
    having count(legal_entity_number) = count(*) and count(distinct legal_entity_number) = 1
), numbered as (
    select *,
           date_diff('month', date '2000-01-01', observed_on)
           - 6 * row_number() over (
               partition by system_name, service_code, establishment_number, legal_entity_number
               order by observed_on
           ) as series
    from unambiguous
)
select system_name, service_code, establishment_number, legal_entity_number,
       min(observed_on) as first_observed_on, max(observed_on) as last_observed_on,
       count(*) as observation_count,
       last_day(max(observed_on) + interval '6 months') as next_check_on
from numbered
group by system_name, service_code, establishment_number, legal_entity_number, series;
