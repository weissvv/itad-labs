{{ config(materialized='ephemeral') }}

select
    *,
    (
        name is null
        or trim(name) = ''
        or year is null
        or count(*) over (partition by lower(trim(name)), year) > 1
    ) as v_key,
    coalesce(
        year < {{ var("study_year_min") }} or year > {{ var("study_year_max") }},
        false
    ) as v_period,
    (
        score is null
        or score < 0
        or score > 10
        or votes is null
        or votes < 1
        or votes <> floor(votes)
    ) as v_score_votes,
    (
        runtime is null
        or runtime <= 0
        or runtime <> floor(runtime)
    ) as v_runtime,
    (
        budget is null
        or budget <= 0
        or gross is null
        or gross <= 0
    ) as v_financials,
    (
        rating is null
        or trim(rating) not in ('G', 'PG', 'PG-13', 'R', 'NC-17')
    ) as v_mpaa
from {{ source('raw', 'movie_industry') }}
