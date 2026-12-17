select
    s.name as movie_title,
    s.year as release_year,
    concat((s.year // 10) * 10, '-', (s.year // 10) * 10 + 9) as release_decade,
    s.genre as genre,
    s.rating as rating,
    s.score as imdb_score,
    s.votes as imdb_votes,
    s.budget as budget_usd,
    s.gross as gross_usd,
    case
        when not s.quality_incomplete_financials then s.gross / s.budget
        else null
    end as gross_to_budget_ratio,
    case
        when not s.quality_incomplete_financials then s.gross >= s.budget
        else null
    end as is_gross_ge_budget,
    s.quality_incomplete_financials as incomplete_financials_flag,
    s.quality_nonstandard_rating as nonstandard_rating_flag
from {{ ref('staging') }} as s
order by s.year, lower(s.name)
