with checks as (
    select
        'genre_films_balance' as check_name,
        cast((select sum(films_count) from {{ ref('genre_metrics') }}) as double) as actual,
        cast((select films_count from {{ ref('overall_metrics') }}) as double) as expected
    union all
    select
        'segment_films_balance',
        cast((select sum(films_count) from {{ ref('segment_metrics') }}) as double),
        cast((select films_count from {{ ref('overall_metrics') }}) as double)
    union all
    select
        'decade_films_balance',
        cast((select sum(films_count) from {{ ref('decade_totals') }}) as double),
        cast((select films_count from {{ ref('overall_metrics') }}) as double)
    union all
    select
        'genre_percent_sum',
        cast((select sum(percent_of_films) from {{ ref('genre_metrics') }}) as double),
        cast(100.0 as double)
    union all
    select
        'recoup_rate_consistency',
        cast((
            select 100.0 * sum(recouped_count) / nullif(sum(complete_fin_count), 0)
            from {{ ref('genre_metrics') }}
        ) as double),
        cast((select recoup_rate_pct from {{ ref('overall_metrics') }}) as double)
    union all
    select
        'distribution_scores_balance',
        cast((select count(imdb_score) from {{ ref('distribution_values') }}) as double),
        cast((select films_count from {{ ref('overall_metrics') }}) as double)
    union all
    select
        'distribution_ratios_balance',
        cast((select count(gross_to_budget_ratio) from {{ ref('distribution_values') }}) as double),
        cast((select complete_fin_count from {{ ref('overall_metrics') }}) as double)
)
select *
from checks
where abs(actual - expected) >= 1e-4
   or actual is null
   or expected is null
