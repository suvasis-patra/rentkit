-- migrate:up
ALTER TABLE stripe_accounts
    ADD COLUMN stripe_account_transfers_enabled BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE payments
    DROP CONSTRAINT payments_payment_status_check;

ALTER TABLE payments
    ADD CONSTRAINT payments_payment_status_check
        CHECK (
            payment_status IN (
                'pending',
                'requires_payment_method',
                'requires_confirmation',
                'requires_action',
                'processing',
                'requires_capture',
                'succeeded',
                'canceled'
            )
        );

CREATE UNIQUE INDEX uq_equipments_vendor_equipment
    ON equipments (equipment_vendor_id, pk_equipment);

ALTER TABLE bookings
    DROP CONSTRAINT bookings_booking_equipment_id_fkey;

ALTER TABLE bookings
    ADD CONSTRAINT bookings_equipment_vendor_consistency_fkey
        FOREIGN KEY (booking_vendor_id, booking_equipment_id)
        REFERENCES equipments (equipment_vendor_id, pk_equipment)
        ON DELETE RESTRICT;

-- migrate:down
ALTER TABLE bookings
    DROP CONSTRAINT bookings_equipment_vendor_consistency_fkey;

ALTER TABLE bookings
    ADD CONSTRAINT bookings_booking_equipment_id_fkey
        FOREIGN KEY (booking_equipment_id)
        REFERENCES equipments (pk_equipment)
        ON DELETE RESTRICT;

DROP INDEX uq_equipments_vendor_equipment;

ALTER TABLE payments
    DROP CONSTRAINT payments_payment_status_check;

ALTER TABLE payments
    ADD CONSTRAINT payments_payment_status_check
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
        );

ALTER TABLE stripe_accounts
    DROP COLUMN stripe_account_transfers_enabled;
