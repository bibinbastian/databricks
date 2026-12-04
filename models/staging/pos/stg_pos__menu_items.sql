select
    raw:menu_item_id::varchar        as menu_item_id,
    trim(raw:name::varchar)          as menu_item_name,
    lower(raw:category::varchar)     as menu_category,
    raw:food_cost::number(12,4)      as unit_food_cost,
    _loaded_at
from {{ source('pos', 'menu_items') }}
qualify row_number() over (partition by menu_item_id order by _loaded_at desc) = 1