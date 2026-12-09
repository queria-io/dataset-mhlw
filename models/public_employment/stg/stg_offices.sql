-- raw_offices with the published column names
select
    * exclude (prefecture_name),
    prefecture_name as prefecture
from {{ ref('raw_offices') }}
