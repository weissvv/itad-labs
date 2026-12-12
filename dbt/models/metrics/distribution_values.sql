select
    movie_title,
    release_year,
    release_decade,
    genre,
    imdb_score,
    budget_usd,
    gross_usd,
    gross_to_budget_ratio,
    incomplete_financials_flag
from {{ ref('analysis_base') }}
order by release_year, lower(movie_title)
