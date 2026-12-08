-- migrate:up

CREATE TABLE payments (
    pk_payment UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    payment_booking_id UUID NOT NULL
        REFERENCES bookings(pk_booking)
        ON DELETE RESTRICT,

    payment_type TEXT NOT NULL
        CHECK (
            payment_type IN ('rental', 'security_deposit')
        ),

    -- Stripe identifiers
    stripe_checkout_session_id TEXT UNIQUE,
    stripe_payment_intent_id TEXT UNIQUE,

    -- Stable key used when creating the Stripe operation
    idempotency_key TEXT NOT NULL UNIQUE,

    -- Amounts in minor currency units (e.g. USD cents)
    payment_amount BIGINT NOT NULL
        CHECK (payment_amount > 0),

    payment_amount_captured BIGINT NOT NULL DEFAULT 0
        CHECK (
            payment_amount_captured >= 0
            AND payment_amount_captured <= payment_amount
        ),

    payment_currency CHAR(3) NOT NULL DEFAULT 'usd'
        CHECK (payment_currency ~ '^[a-z]{3}$'),

    payment_status TEXT NOT NULL DEFAULT 'requires_payment_method'
        CHECK (
            payment_status IN (
                'requires_payment_method',
                'requires_confirmation',
                'requires_action',
                'processing',
                'requires_capture',
                'succeeded',
                'canceled'
            )
        ),

    payment_failure_code TEXT,
    payment_failure_message TEXT,

    payment_created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    payment_updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    -- Checkout Sessions are only used for rental payments
    CONSTRAINT payments_checkout_only_for_rental
        CHECK (
            payment_type = 'rental'
            OR stripe_checkout_session_id IS NULL
        )
);

-- Find all payment attempts for a booking
CREATE INDEX idx_payments_booking_type_created_at
ON public.payments(payment_booking_id, payment_type, payment_created_at DESC);

-- Automatically update updated_at
CREATE TRIGGER set_payments_updated_at
BEFORE UPDATE ON payments
FOR EACH ROW
EXECUTE FUNCTION trigger_set_updated_at();


-- migrate:down

