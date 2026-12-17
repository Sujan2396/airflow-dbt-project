select
    distinct
    products_product_id,
    products_product_name,
    products_price,
    products_category,
    products_brand,
    products_created_timestamp,
    products_updated_timestamp,
    products_is_active,
    products_processed_at,
    current_timestamp() as products_gold_processed_at
from
    {{ ref('obt_b') }}