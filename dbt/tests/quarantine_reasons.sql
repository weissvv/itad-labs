select *
from {{ ref('quarantine') }}
where nullif(trim(quality_rule_ids), '') is null
   or nullif(trim(quarantine_reason), '') is null
