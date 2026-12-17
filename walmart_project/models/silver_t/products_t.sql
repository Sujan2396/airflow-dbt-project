
{{
    config(
        materialized='incremental',
        unique_key='product_id'
    )
}}
select *, current_timestamp() as processed_at
from 
{{ source('walmart_databricks', 'products') }} 
{% if is_incremental() %}
    where updated_timestamp > (SELECT COALESCE(MAX(updated_timestamp),'1970-01-01') FROM {{ this }})
{% endif %}
;