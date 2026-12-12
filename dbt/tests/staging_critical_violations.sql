with keyed as (
    select
        *,
        count(*) over (partition by lower(trim(name)), year) as key_cnt
    from {{ ref('staging') }}
)
select *
from keyed
where name is null
   or trim(name) = ''
   or year is null
   or key_cnt > 1
   or year < {{ var("study_year_min") }}
   or year > {{ var("study_year_max") }}
   or score is null
   or score < 0
   or score > 10
   or votes is null
   or votes < 1
   or runtime is null
   or runtime <= 0
