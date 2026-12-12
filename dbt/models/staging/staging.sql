select
    nullif(trim(name), '') as name,
    nullif(trim(rating), '') as rating,
    nullif(trim(genre), '') as genre,
    cast(year as integer) as year,
    nullif(trim(released), '') as released,
    cast(score as double) as score,
    cast(votes as bigint) as votes,
    nullif(trim(director), '') as director,
    nullif(trim(writer), '') as writer,
    nullif(trim(star), '') as star,
    nullif(trim(country), '') as country,
    cast(budget as double) as budget,
    cast(gross as double) as gross,
    nullif(trim(company), '') as company,
    cast(runtime as integer) as runtime,
    v_financials as quality_incomplete_financials,
    v_mpaa as quality_nonstandard_rating
from {{ ref('checked_movies') }}
where not (v_key or v_period or v_score_votes or v_runtime)
order by year nulls last, lower(trim(name)) nulls last
