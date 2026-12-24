-- Package chosen in the patient app and handed off to the (separate) booking system.
CREATE TABLE booking_handoffs (
  handoff_id        VARCHAR(40)  NOT NULL PRIMARY KEY,
  token_hash        CHAR(64)     NOT NULL UNIQUE,
  screening_id      VARCHAR(40)  NOT NULL,
  line_user_id      VARCHAR(64)  NOT NULL,
  package_code      VARCHAR(20)  NOT NULL,
  recommended_codes JSON         NOT NULL,
  price_thb         DECIMAL(10,2) NULL,
  status            ENUM('pending','opened','booked','cancelled','expired') NOT NULL DEFAULT 'pending',
  created_at        DATETIME(3)  NOT NULL,
  expires_at        DATETIME(3)  NOT NULL,
  opened_at         DATETIME(3)  NULL,
  appointment_at    DATETIME(3)  NULL,
  booking_ref       VARCHAR(64)  NULL,
  KEY ix_handoffs_screening (screening_id),
  CONSTRAINT fk_handoffs_screening FOREIGN KEY (screening_id) REFERENCES screenings (screening_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
