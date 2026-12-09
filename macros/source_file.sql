{# 取得したファイルの記録 (.queria/<主題>_source_file.parquet、source_file.py が書く)。取得したままの形 #}
{% macro source_file_raw(topic) %}
select * from read_parquet('.queria/{{ topic }}_source_file.parquet')
{% endmacro %}

{# 取得したファイルの記録を型付けする #}
{% macro source_file_stg(raw) %}
select
    url as source_url,
    page_url,
    sha256,
    bytes,
    media_type,
    cast(retrieved_at as timestamptz) as retrieved_at,
    etag,
    last_modified
from {{ ref(raw) }}
{% endmacro %}
