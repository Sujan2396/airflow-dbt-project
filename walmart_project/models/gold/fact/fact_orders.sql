select
    orders_order_id,
    order_items_order_item_id,
    orders_customer_id,
    employees_employee_id,
    order_items_product_id,
    orders_total_amount,
    order_items_quantity,
    order_items_unit_price,
    order_items_line_amount
from {{ ref('obt_b') }}

