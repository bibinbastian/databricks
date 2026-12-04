select
    raw:location_id::varchar              as restaurant_id,
    initcap(trim(raw:name::varchar))      as restaurant_name,
    raw:address.street::varchar           as street_address,
    initcap(raw:address.city::varchar)    as city,
    upper(raw:address.state::varchar)     as state,
    raw:address.zip::varchar              as postal_code,
    raw:region::varchar                   as region,
    raw:format::varchar                   as restaurant_format,  -- drive_thru, dine_in, express
    raw:opened_on::date                   as opened_date,
    raw:is_active::boolean                as is_active,
    raw:timezone::varchar                 as timezone,
    _loaded_at
from {{ source('pos', 'restaurants') }}
qualify row_number() over (partition by restaurant_id order by _loaded_at desc) = 1