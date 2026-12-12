# dbt и DuckDB

dbt использует DuckDB (`:memory:`) во время выполнения SQL и материализует результаты моделей как внешние Parquet-файлы в SeaweedFS:

```text
raw в SeaweedFS → DuckDB + dbt → staging / quarantine → mart (movies) → метрики анализа.
```

Внешний формат и путь сохранения задаются в [`dbt_project.yml`](dbt_project.yml) и макросе [`external_location`](macros/external_location.sql):

- `models/staging/*` (`staging`, `quarantine`) → `s3://staging/movie_industry/source_ingested_on=<дата>/<model>.parquet`;
- `models/marts/*` (`movies`) и `models/metrics/*` → `s3://mart/movie_industry/source_ingested_on=<дата>/<model>.parquet`.

Профиль подключения находится в [`profiles.yml`](profiles.yml) и читает `S3_ENDPOINT`, `S3_ACCESS_KEY` и `S3_SECRET_KEY` из переменных окружения. На хосте используется `localhost:8333`, а внутри контейнеров Airflow — `seaweedfs:8333` (запуск оркестрируется DAG `build_movie_industry`).

Основные команды для локального запуска и генерации документации:

```bash
uv run --env-file .env dbt debug --project-dir dbt --profiles-dir dbt
uv run --env-file .env dbt build --project-dir dbt --profiles-dir dbt --vars '{"source_ingested_on": "2026-10-24", "study_year_min": 1980, "study_year_max": 2019}'
uv run --env-file .env dbt docs generate --project-dir dbt --profiles-dir dbt --vars '{"source_ingested_on": "2026-10-24", "study_year_min": 1980, "study_year_max": 2019}'
uv run --env-file .env dbt docs serve --project-dir dbt --profiles-dir dbt --port 8081
```
