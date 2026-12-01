{# 取得したファイルの一覧。1 行が 1 つのファイル #}

{{ config(materialized='table', alias='source_file') }}

select *
from {{ ref('stg_iryo_joho_net_source_file') }}
order by url
