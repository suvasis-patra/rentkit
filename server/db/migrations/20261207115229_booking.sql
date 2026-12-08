-- migrate:up
CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE bookings(
      pk_booking UUID PRIMARY KEY DEFAULT gen_random_uuid(),

      booking_customer_id TEXT NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
      booking_vendor_id TEXT NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
      booking_equipment_id UUID NOT NULL REFERENCES equipments(pk_equipment) ON DELETE RESTRICT,
      booking_start_date DATE NOT NULL,
      booking_end_date DATE NOT NULL,

      booking_daily_rate BIGINT NOT NULL CHECK (booking_daily_rate > 0),
      booking_rental_amount BIGINT NOT NULL CHECK (booking_rental_amount > 0),
      booking_deposit_amount BIGINT NOT NULL DEFAULT 0
        CHECK (booking_deposit_amount >= 0),
      booking_commission_amount BIGINT NOT NULL
        CHECK (booking_commission_amount >= 0),
      booking_vendor_amount BIGINT NOT NULL
        CHECK (booking_vendor_amount >= 0),

      booking_currency TEXT NOT NULL DEFAULT 'usd'
        CHECK (booking_currency ~ '^[a-z]{3}$'),

      booking_status TEXT NOT NULL DEFAULT 'pending_payment'
        CHECK (
            booking_status IN (
                'pending_payment',
                'confirmed',
                'active',
                'returned',
                'completed',
                'cancelled'
            )
        ),

      booking_expires_at TIMESTAMPTZ,

      booking_created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
      booking_updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

      -- Rental period must be valid
      CONSTRAINT bookings_valid_dates
         CHECK (booking_end_date > booking_start_date),

      -- Customer cannot rent their own equipment
      CONSTRAINT bookings_different_customer_vendor
         CHECK (booking_customer_id <> booking_vendor_id),

      -- Financial amounts must add up
      CONSTRAINT bookings_financial_amounts
         CHECK (booking_commission_amount + booking_vendor_amount = booking_rental_amount),

      -- Pending bookings must have an expiration time
      CONSTRAINT bookings_pending_expiration
        CHECK (
            booking_status <> 'pending_payment'
            OR booking_expires_at IS NOT NULL
        ),

      CONSTRAINT bookings_no_overlapping_reservations
        EXCLUDE USING GIST (
            booking_equipment_id WITH =,
            daterange(booking_start_date, booking_end_date, '[)') WITH &&
        )
        WHERE (
            booking_status IN ('pending_payment', 'confirmed', 'active')
        )   
);

-- Customer booking history
CREATE INDEX idx_bookings_customer_created_at
ON public.bookings(booking_customer_id, booking_created_at DESC);

-- Vendor booking dashboard
CREATE INDEX idx_bookings_vendor_created_at
ON public.bookings(booking_vendor_id, booking_created_at DESC);

-- Automatically update updated_at
CREATE TRIGGER set_bookings_updated_at
BEFORE UPDATE ON bookings
FOR EACH ROW
EXECUTE FUNCTION trigger_set_updated_at();

-- migrate:down

