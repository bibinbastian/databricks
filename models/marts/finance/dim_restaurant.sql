select
    {{ dbt_utils.generate_surrogate_key(['restaurant_id']) }} as restaurant_key,
    restaurant_id,
    restaurant_name,
    street_address,
    city,
    state,
    postal_code,
    region,
    restaurant_format,
    opened_date,
    datediff('month', opened_date, current_date) as months_open,
    is_active,
    timezone
from {{ ref('stg_pos__restaurants') }}