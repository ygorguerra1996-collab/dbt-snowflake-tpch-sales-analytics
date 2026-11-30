with parts as (
select * from {{ref('__parts')}}

),


select 
{{ dbt_utils.generate_surrogate_key(['part_id']) }} as part_key_surrogate,
PART_ID,
PART_NAME,
MANUFACTURER,
BRAND,
PART_TYPE,
PART_SIZE,
CONTAINER,
RETAIL_PRICE
from parts 