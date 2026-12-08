-- migrate:up

CREATE TABLE webhook_events (
    pk_webhook_event UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    stripe_event_id TEXT NOT NULL UNIQUE,
    webhook_event_type TEXT NOT NULL,
    webhook_event_payload JSONB NOT NULL,

    webhook_event_livemode BOOLEAN NOT NULL DEFAULT FALSE,

    webhook_event_status TEXT NOT NULL DEFAULT 'received'
        CHECK (
            webhook_event_status IN (
                'received',
                'processing',
                'processed',
                'failed'
            )
        ),

    webhook_event_attempts INTEGER NOT NULL DEFAULT 0
        CHECK (webhook_event_attempts >= 0),

    webhook_event_last_error TEXT,

    webhook_event_received_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    webhook_event_processing_started_at TIMESTAMPTZ,
    webhook_event_processed_at TIMESTAMPTZ,

    webhook_event_created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    webhook_event_updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT webhook_events_processed_at_check
        CHECK (
            (webhook_event_status = 'processed' AND webhook_event_processed_at IS NOT NULL)
            OR
            (webhook_event_status <> 'processed' AND webhook_event_processed_at IS NULL)
        )
);

CREATE INDEX idx_webhook_events_status_received_at
ON webhook_events(webhook_event_status, webhook_event_received_at)
WHERE webhook_event_status IN ('received', 'failed');

CREATE TRIGGER set_webhook_events_updated_at
BEFORE UPDATE ON webhook_events
FOR EACH ROW
EXECUTE FUNCTION trigger_set_updated_at();



-- migrate:down

