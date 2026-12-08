-- migrate:up
ALTER TABLE equipments
    ALTER COLUMN equipment_daily_rate DROP DEFAULT;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = current_schema()
          AND table_name = 'equipments'
          AND column_name = 'equipment_deposite_amount'
    ) THEN
        ALTER TABLE equipments
            RENAME COLUMN equipment_deposite_amount TO equipment_deposit_amount;
    END IF;
END;
$$;

-- migrate:down
ALTER TABLE equipments
    RENAME COLUMN equipment_deposit_amount TO equipment_deposite_amount;

ALTER TABLE equipments
    ALTER COLUMN equipment_daily_rate SET DEFAULT 0;
