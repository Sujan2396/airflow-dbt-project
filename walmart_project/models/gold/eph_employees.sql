select
    distinct
    employees_employee_id,
    employees_first_name,
    employees_last_name,
    employees_email,
    employees_job_title,
    employees_salary,
    employees_store_id,
    employees_created_timestamp,
    employees_updated_timestamp,
    employees_is_active,
    employees_processed_at,
    current_timestamp() as employees_gold_processed_at
from
    {{ ref('obt_b') }}