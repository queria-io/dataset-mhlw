{# 医療機関コードの履歴。1 行 = 1 つのコードの名称と指定年月日が同じだった期間。毎月の一覧の全部から毎回作り直す。
   - 一覧は都道府県と点数表ごとに時点がずれるので、その組の中で前後の一覧を比べる
   - 期間の境目は一覧の時点。[listed_from, listed_to) の形で、最新の一覧にある期間は listed_to が NULL
   - 引き継いだコードは、コードが消えた一覧に初めて現れた、都道府県・点数表・電話番号が同じコード。
     候補が 1 対 1 に決まらなければ NULL #}

with lists as (
    select
        *,
        row_number() over by_list as list_number,
        lead(as_of) over by_list as next_as_of
    from (select distinct prefecture_code, fee_schedule, as_of from {{ ref('stg_institution_lists') }})
    window by_list as (partition by prefecture_code, fee_schedule order by as_of)
),

listed as (
    select
        i.*,
        l.list_number,
        l.next_as_of,
        l.list_number - 1 is distinct from lag(l.list_number) over by_code
            or i.name is distinct from lag(i.name) over by_code
            or i.designated_on is distinct from lag(i.designated_on) over by_code as is_start
    from {{ ref('stg_institution_lists') }} as i
    join lists as l using (prefecture_code, fee_schedule, as_of)
    window by_code as (partition by i.medical_institution_code order by i.as_of)
),

numbered as (
    select *, count(*) filter (where is_start) over (partition by medical_institution_code order by as_of) as period
    from listed
),

periods as (
    select
        medical_institution_code,
        any_value(prefecture_code) as prefecture_code,
        any_value(fee_schedule) as fee_schedule,
        any_value(name) as name,
        any_value(designated_on) as designated_on,
        min(as_of) as listed_from,
        arg_max_null(next_as_of, as_of) as listed_to,
        arg_min_null(phone_digits, as_of) as first_phone,
        arg_max_null(phone_digits, as_of) as last_phone,
        period
    from numbered
    group by medical_institution_code, period
),

successors as (
    select g.medical_institution_code, g.listed_to, n.medical_institution_code as successor
    from (
        select * from periods as p
        where listed_to is not null
            and not exists (
                select 1 from periods as q
                where q.medical_institution_code = p.medical_institution_code and q.listed_from = p.listed_to
            )
    ) as g
    join periods as n
        on n.period = 1
        and n.prefecture_code = g.prefecture_code
        and n.fee_schedule = g.fee_schedule
        and n.listed_from = g.listed_to
        and n.first_phone = g.last_phone
    qualify count(*) over (partition by g.medical_institution_code, g.listed_to) = 1
        and count(*) over (partition by n.medical_institution_code) = 1
)

select
    p.medical_institution_code,
    p.name,
    p.designated_on,
    p.listed_from,
    p.listed_to,
    s.successor as successor_medical_institution_code
from periods as p
left join successors as s using (medical_institution_code, listed_to)
order by p.medical_institution_code, p.listed_from
