{# 取得したファイルの一覧。1 行が 1 つのファイル #}

{{ config(materialized='table', alias='source_file') }}

select *
from {{ ref('stg_kaigo_source_file') }}
order by url
