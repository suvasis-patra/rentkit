-- migrate:up
CREATE TABLE stripe_accounts(
      pk_stripe_account UUID PRIMARY KEY DEFAULT gen_random_uuid(),

      stripe_account_vendor_id TEXT NOT NULL UNIQUE REFERENCES profiles (id) ON DELETE RESTRICT,
      stripe_account_id TEXT NOT NULL UNIQUE,

      stripe_account_type TEXT NOT NULL DEFAULT 'express'
         CHECK (stripe_account_type IN ('express')),

    stripe_account_charges_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    stripe_account_payouts_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    stripe_account_details_submitted BOOLEAN NOT NULL DEFAULT FALSE,

    stripe_account_onboarding_completed_at TIMESTAMPTZ,

    stripe_account_created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    stripe_account_updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER set_stripe_accounts_updated_at
BEFORE UPDATE ON stripe_accounts
FOR EACH ROW
EXECUTE FUNCTION trigger_set_updated_at();

-- migrate:down

