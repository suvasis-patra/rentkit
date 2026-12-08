-- migrate:up

CREATE TABLE transfers (
    pk_transfer UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    transfer_booking_id UUID NOT NULL UNIQUE
        REFERENCES bookings(pk_booking)
        ON DELETE RESTRICT,

    transfer_stripe_account_id UUID NOT NULL
        REFERENCES stripe_accounts(pk_stripe_account)
        ON DELETE RESTRICT,

    stripe_transfer_id TEXT UNIQUE,

    transfer_idempotency_key TEXT NOT NULL UNIQUE,

    transfer_amount BIGINT NOT NULL
        CHECK (transfer_amount > 0),

    transfer_amount_reversed BIGINT NOT NULL DEFAULT 0
        CHECK (
            transfer_amount_reversed >= 0
            AND transfer_amount_reversed <= transfer_amount
        ),

    transfer_currency CHAR(3) NOT NULL DEFAULT 'usd'
        CHECK (transfer_currency ~ '^[a-z]{3}$'),

    transfer_status TEXT NOT NULL DEFAULT 'pending'
        CHECK (
            transfer_status IN (
                'pending',
                'succeeded',
                'failed',
                'partially_reversed',
                'reversed'
            )
        ),

    transfer_failure_code TEXT,
    transfer_failure_message TEXT,

    transfer_succeeded_at TIMESTAMPTZ,

    transfer_created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    transfer_updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT transfers_reversal_status_check
        CHECK (
            (transfer_status = 'partially_reversed'
                AND transfer_amount_reversed > 0
                AND transfer_amount_reversed < transfer_amount)
            OR
            (transfer_status = 'reversed'
                AND transfer_amount_reversed = transfer_amount)
            OR
            (transfer_status NOT IN ('partially_reversed', 'reversed')
                AND transfer_amount_reversed = 0)
        ),

    CONSTRAINT transfers_success_requires_stripe_id
        CHECK (
            transfer_status NOT IN (
                'succeeded',
                'partially_reversed',
                'reversed'
            )
            OR stripe_transfer_id IS NOT NULL
        )
);

CREATE INDEX idx_transfers_stripe_account_id
ON transfers(transfer_stripe_account_id);

CREATE TRIGGER set_transfers_updated_at
BEFORE UPDATE ON transfers
FOR EACH ROW
EXECUTE FUNCTION trigger_set_updated_at();



-- migrate:down

