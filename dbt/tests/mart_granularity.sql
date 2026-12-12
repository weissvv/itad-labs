with counts as (
    select
        (select count(*) from {{ ref('staging') }}) as staging_rows,
        (select count(*) from {{ ref('movies') }}) as mart_rows,
        (
            select count(*)
            from (
                select lower(movie_title), release_year
                from {{ ref('movies') }}
                group by lower(movie_title), release_year
                having count(*) > 1
            )
        ) as duplicate_keys
)
select *
from counts
where staging_rows <> mart_rows
   or duplicate_keys > 0
