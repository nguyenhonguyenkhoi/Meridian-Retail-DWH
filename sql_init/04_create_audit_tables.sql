-- Chạy file này trong database meridian_dwh

CREATE TABLE IF NOT EXISTS gold.pipeline_audit_logs (
    log_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    dag_run_id TEXT,
    task_id TEXT,
    batch_id TEXT,

    batch_started_at TIMESTAMPTZ,
    batch_finished_at TIMESTAMPTZ,
    duration_seconds NUMERIC(12,3),

    rows_extracted INTEGER DEFAULT 0,
    rows_inserted INTEGER DEFAULT 0,
    rows_updated INTEGER DEFAULT 0,
    rows_deleted INTEGER DEFAULT 0,
    rows_rejected INTEGER DEFAULT 0,
    rows_loaded_gold INTEGER DEFAULT 0,

    dq_test_status TEXT,
    pipeline_status TEXT NOT NULL,
    failure_step TEXT,
    error_message TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT chk_pipeline_status
        CHECK (
            pipeline_status IN (
                'SUCCEEDED',
                'FAILED',
                'RETRIED',
                'DATA_QUALITY_BLOCKED'
            )
        ),

    CONSTRAINT chk_dq_test_status
        CHECK (
            dq_test_status IS NULL
            OR dq_test_status IN (
                'PASSED',
                'FAILED',
                'SKIPPED',
                'NOT_RUN'
            )
        )
);

CREATE INDEX IF NOT EXISTS idx_pipeline_audit_dag_run_id
    ON gold.pipeline_audit_logs (dag_run_id);

CREATE INDEX IF NOT EXISTS idx_pipeline_audit_batch_id
    ON gold.pipeline_audit_logs (batch_id);

CREATE INDEX IF NOT EXISTS idx_pipeline_audit_created_at
    ON gold.pipeline_audit_logs (created_at DESC);

CREATE INDEX IF NOT EXISTS idx_pipeline_audit_pipeline_status
    ON gold.pipeline_audit_logs (pipeline_status);