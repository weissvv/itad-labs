{{ config(materialized='ephemeral') }}

select *
from {{ ref('movies') }}
where release_year between {{ var("study_year_min") }} and {{ var("study_year_max") }}
