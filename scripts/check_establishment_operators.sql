-- 同じ事業所が複数のサービスを提供する場合があるため、サービスごとの重複を数える。
with records as (
    select 'long_term_care' as system_name, * from mhlw.long_term_care.establishment_operators
    union all
    select 'disability_welfare', * from mhlw.disability_welfare.establishment_operators
),
keys as (
    select system_name, observed_on, service_code, establishment_number,
           count(distinct legal_entity_number) as operators
    from records
    group by all
),
conflicts as (
    select system_name, observed_on, count_if(operators > 1) as conflicting_keys
    from keys
    group by all
)
select system_name, observed_on, count(*) as records_count,
       count(distinct service_code) as services,
       count_if(establishment_number is null or trim(establishment_number) = '') as missing_numbers,
       count_if(not case when system_name = 'long_term_care'
           then regexp_full_match(establishment_number, '[0-9]{2}[0-9AB][0-9]{7}')
           else regexp_full_match(establishment_number, '[0-9]{10}') end) as unexpected_numbers,
       count_if(legal_entity_number is null) as missing_or_invalid_operators,
       count_if(source_sha256 is null or not regexp_full_match(source_sha256, '[a-f0-9]{64}')) as invalid_hashes,
       count_if(observed_on is null or observed_on <> last_day(observed_on) or
           case when system_name = 'long_term_care' then month(observed_on) not in (6,12)
           else month(observed_on) not in (3,9) end) as invalid_dates,
       count(*) - count(distinct r) as repeated_rows,
       max(conflicting_keys) as conflicting_keys
from records as r
left join conflicts using (system_name, observed_on)
group by system_name, observed_on
order by system_name, observed_on;
