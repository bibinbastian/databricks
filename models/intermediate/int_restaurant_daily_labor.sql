select
    restaurant_id,
    clock_in_at::date               as business_date,
    sum(hours_worked)               as labor_hours,
    sum(hours_worked * hourly_rate) as labor_cost
from {{ ref('stg_pos__labor_shifts') }}
group by 1, 2