import time
from airflow.sdk import dag, task
from airflow.operators.bash import BashOperator
from databricks.sdk import WorkspaceClient
from databricks.sdk.service.jobs import RunResultState, RunLifeCycleState
from pendulum import datetime
import pendulum

@dag(
        dag_id="orchestrate",
        schedule="0 11 * * *",
        catchup=False,
        start_date=pendulum.datetime(year=2026, month=10, day=18, tz="America/New_York"),
)

def orchestrate():
    @task
    def ingest_cdc():
        w = WorkspaceClient()

        job_trigger = w.jobs.run_now(job_id=731737178473732)

        while True:

            job_run = w.jobs.get_run(job_trigger.run_id)

            print(f"Job run state: {job_run.state.life_cycle_state}, result state: {job_run.state.result_state}")

            if job_run.state.life_cycle_state in [RunLifeCycleState.TERMINATED, RunLifeCycleState.SKIPPED, RunLifeCycleState.INTERNAL_ERROR]:
                if job_run.state.result_state == RunResultState.SUCCESS:
                    print("Job completed successfully.")
                    break
                else:
                    raise Exception(f"Job failed with state: {job_run.state.result_state}")
            time.sleep(5)  # Wait for 5 seconds before checking the job status again

    @task.bash
    def clean_targets():
        return "rm -rf /opt/airflow/walmart_project/target && rm -rf /opt/airflow/walmart_project/logs"
    
    @task.bash
    def source_freshness():
        #Manually set the working directory to the Walmart project before running dbt source freshness
        return (
            "rm -rf /opt/airflow/walmart_project/target && "
            "cd /opt/airflow/walmart_project && "
            "dbt source freshness --profiles-dir /opt/airflow"
        )

    silver_technical = BashOperator(
        task_id="silver_technical",
        bash_command="cd /opt/airflow/walmart_project && dbt run --select silver_t")

    silver_technical_tests = BashOperator(
        task_id="silver_technical_tests",
        bash_command="cd /opt/airflow/walmart_project && dbt test --select silver_t")

    silver_technical_business = BashOperator(
        task_id="silver_technical_business",
        bash_command="cd /opt/airflow/walmart_project && dbt run --select silver_b")

    silver_technical_business_tests = BashOperator(
        task_id="silver_technical_business_tests",
        bash_command="cd /opt/airflow/walmart_project && dbt test --select silver_b")

    gold_ephemeral = BashOperator(
        task_id="gold_ephemeral",
        bash_command="cd /opt/airflow/walmart_project && dbt run --select gold/ephemeral")

    gold_dimensions = BashOperator(
        task_id="gold_dimensions",
        bash_command="cd /opt/airflow/walmart_project && dbt snapshot")

    gold_facts = BashOperator(
        task_id="gold_facts",
        bash_command="cd /opt/airflow/walmart_project && dbt run --select gold/fact")

    ingest_cdc() >> clean_targets() >> source_freshness() >> silver_technical >> silver_technical_tests >> silver_technical_business >> silver_technical_business_tests >> gold_ephemeral >> gold_dimensions >> gold_facts

orchestrate_dag = orchestrate()