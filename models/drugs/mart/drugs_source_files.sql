{# 取得したファイルの一覧。1 行が 1 つのファイル #}

select *
from {{ ref('stg_drugs_source_files') }}
order by source_url
