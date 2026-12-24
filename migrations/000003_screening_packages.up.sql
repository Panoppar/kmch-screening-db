-- Packages the engine recommended for a screening (compared later against
-- booking_handoffs to compute recommended -> handed-off -> booked).
CREATE TABLE screening_packages (
  screening_id  VARCHAR(40) NOT NULL,
  package_code  VARCHAR(20) NOT NULL,
  PRIMARY KEY (screening_id, package_code),
  CONSTRAINT fk_sp_screening FOREIGN KEY (screening_id) REFERENCES screenings (screening_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
