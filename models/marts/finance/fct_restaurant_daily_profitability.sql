{{ config(
    materialized = 'incremental',
    unique_key   = ['restaurant_id', 'business_date'],
    incremental_strategy = 'merge',
    cluster_by   = ['business_date']
) }}

with orders as (
    select
        restaurant_id,
        closed_at_utc::date   as business_date,
        count(*)              as order_count,
        sum(gross_sales)      as gross_sales,
        sum(discount_amount)  as discounts,
        sum(refund_amount)    as refunds
    from {{ ref('stg_pos__orders') }}
    where order_status = 'closed'
    {% if is_incremental() %}
      -- 3-day lookback catches late-arriving / refunded orders
      and closed_at_utc::date >= (select dateadd('day', -3, max(business_date)) from {{ this }})
    {% endif %}
    group by 1, 2
),

cogs as (
    select restaurant_id, business_date, sum(line_food_cost) as food_cost
    from {{ ref('int_order_items_costed') }}
    group by 1, 2
),

labor as (
    select * from {{ ref('int_restaurant_daily_labor') }}
),

final as (
    select
        o.restaurant_id,
        o.business_date,
        o.order_count,
        o.gross_sales,
        o.discounts,
        o.refunds,
        o.gross_sales - o.discounts - o.refunds                         as net_sales,
        coalesce(c.food_cost, 0)                                        as food_cost,
        coalesce(l.labor_cost, 0)                                       as labor_cost,
        coalesce(l.labor_hours, 0)                                      as labor_hours,
        (o.gross_sales - o.discounts - o.refunds)
          - coalesce(c.food_cost, 0) - coalesce(l.labor_cost, 0)        as prime_profit
    from orders o
    left join cogs  c using (restaurant_id, business_date)
    left join labor l using (restaurant_id, business_date)
)

select
    f.*,
    d.restaurant_key,
    d.restaurant_name,
    d.city,
    d.state,
    d.region,
    d.restaurant_format,
    div0(f.net_sales, f.order_count)                     as avg_check,
    div0(f.food_cost, f.net_sales)                       as food_cost_pct,
    div0(f.labor_cost, f.net_sales)                      as labor_cost_pct,
    div0(f.food_cost + f.labor_cost, f.net_sales)        as prime_cost_pct,
    div0(f.prime_profit, f.net_sales)                    as prime_margin_pct,
    div0(f.net_sales, f.labor_hours)                     as sales_per_labor_hour
from final f
left join {{ ref('dim_restaurant') }} d using (restaurant_id)