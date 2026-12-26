{# 毎月の「コード内容別医療機関一覧表」（mhlw._source.institution_lists）を、取得したままの形で読む #}

select * from {{ source('institution_source', 'institution_lists') }}
