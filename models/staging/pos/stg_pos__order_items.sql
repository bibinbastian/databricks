select
    o.order_id,
    o.restaurant_id,
    o.closed_at_utc,
    li.value:line_id::varchar          as order_line_id,
    li.value:menu_item_id::varchar     as menu_item_id,
    li.value:quantity::number(10,2)    as quantity,
    li.value:unit_price::number(12,2)  as unit_price,
    li.value:quantity::number(10,2) * li.value:unit_price::number(12,2) as line_gross_sales
from {{ ref('stg_pos__orders') }} o,
     lateral flatten(input => o.line_items_json) li
where o.order_status = 'closed'