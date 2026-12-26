{# 毎月の一覧のうち、履歴に使う列の型変換。電話番号は数字だけにする。 #}

select
    cast(as_of as DATE) as as_of,
    prefecture_code,
    fee_schedule,
    medical_institution_code,
    name,
    nullif(regexp_replace(phone, '[^0-9]', '', 'g'), '') as phone_digits,
    cast(designated_on as DATE) as designated_on
from {{ ref('raw_institution_lists') }}
