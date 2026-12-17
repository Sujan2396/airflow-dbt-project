select
    distinct
    stores_store_id,
    stores_store_name,
    stores_city,
    stores_country,
    stores_created_timestamp,
    stores_updated_timestamp,
    stores_is_active,
    stores_processed_at,
    current_timestamp() as stores_gold_processed_at
from
    {{ ref('obt_b') }}