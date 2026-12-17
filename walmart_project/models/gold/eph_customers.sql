select
    distinct
    customers_customer_id,
    customers_first_name,
    customers_last_name,
    customers_email,
    customers_phone,
    customers_province,
    customers_country,
    customers_created_timestamp,
    customers_updated_timestamp,
    customers_is_active,
    customers_processed_at,
    current_timestamp() as customers_gold_processed_at
from
    {{ ref('obt_b') }}