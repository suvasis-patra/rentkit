-- migrate:up
CREATE TABLE equipments(
      pk_equipment UUID PRIMARY KEY DEFAULT gen_random_uuid(),

      equipment_vendor_id TEXT NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
      equipment_name TEXT NOT NULL,
      equipment_description TEXT,
      equipment_daily_rate BIGINT NOT NULL CHECK (equipment_daily_rate > 0),
      equipment_deposit_amount BIGINT NOT NULL CHECK (equipment_deposit_amount >= 0),
      equipment_currency CHAR(3) NOT NULL DEFAULT 'usd' CHECK(equipment_currency ~ '^[a-z]{3}$'),
      equipment_is_active BOOLEAN NOT NULL DEFAULT TRUE,

      equipment_created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
      equipment_updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Find all equipment owned by a vendor
CREATE INDEX idx_equipment_vendor_id
ON equipments(equipment_vendor_id);

-- Find active listings, ordered by newest first
CREATE INDEX idx_equipment_active_created_at
ON equipments(equipment_created_at DESC)
WHERE equipment_is_active = TRUE;

-- Automatically update updated_at
CREATE TRIGGER set_equipment_updated_at
BEFORE UPDATE ON equipments
FOR EACH ROW
EXECUTE FUNCTION trigger_set_updated_at();




-- migrate:down

