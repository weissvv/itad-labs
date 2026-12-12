select
    * exclude (v_key, v_period, v_score_votes, v_runtime, v_financials, v_mpaa),
    array_to_string(
        list_filter([
            case when v_key then 'unique_movie_key' end,
            case when v_period then 'year_in_study_period' end,
            case when v_score_votes then 'valid_score_and_votes' end,
            case when v_runtime then 'positive_runtime' end
        ], item -> item is not null),
        ';'
    ) as quality_rule_ids,
    array_to_string(
        list_filter([
            case when v_key then 'Пустой или дублирующийся ключ (name, year)' end,
            case when v_period then 'Год выпуска вне полных десятилетий {{ var("study_year_min") }}–{{ var("study_year_max") }}' end,
            case when v_score_votes then 'Некорректная или неполная пара (score, votes)' end,
            case when v_runtime then 'Отсутствует или неположителен хронометраж runtime' end
        ], item -> item is not null),
        '; '
    ) as quarantine_reason
from {{ ref('checked_movies') }}
where v_key or v_period or v_score_votes or v_runtime
order by year nulls last, lower(trim(name)) nulls last
