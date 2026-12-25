-- 品目リストは 4 つの区分がそろい、コードが一意で、薬価と薬効分類の名称が入っている
select price_listing_code
from {{ ref('drugs_price_list') }}
group by price_listing_code
having count(*) > 1
    or length(price_listing_code) <> 12
    or bool_or(price is null)
    or bool_or(therapeutic_category_name is null)
union all
select 'missing category'
from {{ ref('drugs_price_list') }}
having count(distinct usage_category) <> 4
