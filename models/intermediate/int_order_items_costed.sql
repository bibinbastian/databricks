select
    oi.order_id,
    oi.restaurant_id,
    oi.closed_at_utc::date        as business_date,
    oi.menu_item_id,
    mi.menu_category,
    oi.quantity,
    oi.line_gross_sales,
    oi.quantity * coalesce(mi.unit_food_cost, 0) as line_food_cost
from {{ ref('stg_pos__order_items') }} oi
left join {{ ref('stg_pos__menu_items') }} mi using (menu_item_id)