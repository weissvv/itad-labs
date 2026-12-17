"""DAG ЛР № 8: ожидание загрузки raw и сборка моделей dbt (staging, mart, метрики)."""

from __future__ import annotations

from datetime import datetime

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.sensors.external_task import ExternalTaskSensor

with DAG(
    dag_id="build_movie_industry",
    description="Ожидает загрузку raw-снимка и запускает dbt build для staging, витрины и метрик.",
    start_date=datetime(2026, 10, 24),
    end_date=datetime(2026, 10, 24),
    schedule="@daily",
    catchup=True,
    max_active_runs=1,
    tags=["lab-08", "dbt", "movie-industry"],
    params={
        "study_year_min": 1980,
        "study_year_max": 2019,
    },
) as dag:
    wait_for_movies = ExternalTaskSensor(
        task_id="wait_for_movies",
        external_dag_id="ingest_raw",
        failed_states=["failed"],
        mode="reschedule",
        poke_interval=5,
        timeout=600,
    )

    build = BashOperator(
        task_id="dbt_build",
        cwd="/opt/airflow/project/dbt",
        bash_command=(
            "dbt build --vars '{"
            '"source_ingested_on": "{{ ds }}", '
            '"study_year_min": {{ params.study_year_min }}, '
            '"study_year_max": {{ params.study_year_max }}'
            "}'"
        ),
    )

    wait_for_movies >> build
