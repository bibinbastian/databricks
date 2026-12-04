with source as (
    select * from {{ source('pos', 'orders') }}
),

parsed as (
    select
        raw:order_id::varchar                          as order_id,
        raw:location_id::varchar                       as restaurant_id,
        convert_timezone('UTC', raw:closed_at::timestamp_tz)::timestamp_ntz as closed_at_utc,
        lower(trim(raw:status::varchar))               as order_status,
        lower(trim(raw:channel::varchar))              as order_channel,   -- dine_in, takeout, delivery
        raw:subtotal::number(12,2)                     as gross_sales,
        coalesce(raw:discount_total::number(12,2), 0)  as discount_amount,
        coalesce(raw:tax_total::number(12,2), 0)       as tax_amount,
        coalesce(raw:tip_total::number(12,2), 0)       as tip_amount,
        coalesce(raw:refund_total::number(12,2), 0)    as refund_amount,
        raw:line_items                                 as line_items_json,
        _loaded_at
    from source
    where raw:order_id is not null
)

-- API re-pulls create duplicates; keep latest version
select *
from parsed
qualify row_number() over (partition by order_id order by _loaded_at desc) = 1