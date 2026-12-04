select
    raw:shift_id::varchar                 as shift_id,
    raw:location_id::varchar              as restaurant_id,
    raw:clock_in::timestamp_ntz           as clock_in_at,
    raw:clock_out::timestamp_ntz          as clock_out_at,
    datediff('minute', raw:clock_in::timestamp_ntz, raw:clock_out::timestamp_ntz) / 60.0 as hours_worked,
    raw:hourly_rate::number(10,2)         as hourly_rate
from {{ source('pos', 'labor_shifts') }}
where raw:clock_out is not null
qualify row_number() over (partition by shift_id order by _loaded_at desc) = 1