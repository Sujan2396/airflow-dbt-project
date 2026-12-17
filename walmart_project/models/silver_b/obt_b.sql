{% set configs = [
    {
        "table": ref('orders_t'),
        "columns": """o.order_id as orders_order_id,
            o.customer_id as orders_customer_id,
            o.store_id as orders_store_id,
            o.order_timestamp as orders_order_timestamp,
            o.payment_method as orders_payment_method,
            o.order_status as orders_order_status,
            o.total_amount as orders_total_amount,
            o.created_timestamp as orders_created_timestamp,
            o.updated_timestamp as orders_updated_timestamp,
            o.is_active as orders_is_active,
            o.processed_at as orders_processed_at,
            current_timestamp() as obt_processed_at""",
        "alias": "o"
    },
    {
        "table": ref('customers_t'),
        "columns": """c.customer_id as customers_customer_id,
            c.first_name as customers_first_name,
            c.last_name as customers_last_name,
            c.email as customers_email,
            c.phone as customers_phone,
            c.city as customers_city,
            c.province as customers_province,
            c.country as customers_country,
            c.created_timestamp as customers_created_timestamp,
            c.updated_timestamp as customers_updated_timestamp,
            c.is_active as customers_is_active,
            c.processed_at as customers_processed_at""",
        "alias": "c",
        "join_condition": "o.customer_id = c.customer_id"
    },
    {
        "table": ref('order_items_t'),
        "columns": """oi.order_item_id as order_items_order_item_id,
            oi.order_id as order_items_order_id,
            oi.product_id as order_items_product_id,
            oi.quantity as order_items_quantity,
            oi.unit_price as order_items_unit_price,
            oi.line_amount as order_items_line_amount,
            oi.created_timestamp as order_items_created_timestamp,
            oi.updated_timestamp as order_items_updated_timestamp,
            oi.is_active as order_items_is_active,
            oi.processed_at as order_items_processed_at""",
        "alias": "oi",
        "join_condition": "o.order_id = oi.order_id"
    },
    {
        "table": ref('products_t'),
        "columns": """p.product_id as products_product_id,
            p.product_name as products_product_name,
            p.category as products_category,
            p.brand as products_brand,
            p.price as products_price,
            p.created_timestamp as products_created_timestamp,
            p.updated_timestamp as products_updated_timestamp,
            p.is_active as products_is_active,
            p.processed_at as products_processed_at""",
        "alias": "p",
        "join_condition": "oi.product_id = p.product_id"
    },
    {
        "table": ref('stores_t'),
        "columns": """s.store_id as stores_store_id,
            s.store_name as stores_store_name,
            s.city as stores_city,
            s.province as stores_province,
            s.country as stores_country,
            s.created_timestamp as stores_created_timestamp,
            s.updated_timestamp as stores_updated_timestamp,
            s.is_active as stores_is_active,
            s.processed_at as stores_processed_at""",
        "alias": "s",
        "join_condition": "o.store_id = s.store_id"
    },
    {
        "table": ref('employees_t'),
        "columns": """e.employee_id as employees_employee_id,
            e.store_id as employees_store_id,
            e.first_name as employees_first_name,
            e.last_name as employees_last_name,
            e.email as employees_email,
            e.job_title as employees_job_title,
            e.salary as employees_salary,
            e.created_timestamp as employees_created_timestamp,
            e.updated_timestamp as employees_updated_timestamp,
            e.is_active as employees_is_active,
            e.processed_at as employees_processed_at""",
        "alias": "e",
        "join_condition": "s.store_id = e.store_id"
    }
] %}

select
    {% for config in configs %}
        {{ config["columns"] | trim }}{% if not loop.last %},{% endif %}
    {% endfor %}
from 
    {% for config in configs %}
        {% if loop.first %}
            {{config["table"] }} as {{ config["alias"] }}
        {% else%}
LEFT JOIN
        {{config["table"] }} as {{ config["alias"] }}
        on {{ config["join_condition"] }}
        {% endif %}
    {% endfor %}
