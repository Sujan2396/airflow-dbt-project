select
    distinct
    orders_order_id,
    order_items_order_item_id,
    orders_payment_method,
    orders_order_status,
    orders_created_timestamp,
    orders_updated_timestamp,
    orders_is_active,
    orders_processed_at,
    obt_processed_at,
    current_timestamp() as orders_gold_processed_at
from
    {{ ref('obt_b') }}