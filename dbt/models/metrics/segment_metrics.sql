select
    release_decade,
    genre,
    count(*) as films_count,
    count(*) filter (where not incomplete_financials_flag) as complete_fin_count,
    count(*) filter (where is_gross_ge_budget) as recouped_count,
    median(gross_to_budget_ratio) as median_return_ratio,
    100.0 * count(*) filter (where is_gross_ge_budget)
        / nullif(count(*) filter (where not incomplete_financials_flag), 0) as recoup_rate_pct,
    median(imdb_score) as median_imdb_score
from {{ ref('analysis_base') }}
group by release_decade, genre
order by release_decade, films_count desc, genre
