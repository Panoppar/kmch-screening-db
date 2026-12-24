-- Red flags raised for a screening. routed_to is copied from flag_routes at
-- creation time, so changing a route later never rewrites history.
CREATE TABLE screening_flags (
  flag_id                VARCHAR(40)  NOT NULL PRIMARY KEY,
  screening_id           VARCHAR(40)  NOT NULL,
  flag_code              VARCHAR(20)  NOT NULL,
  flag_group              ENUM('chronic','dependency') NOT NULL,
  found_th               VARCHAR(500) NOT NULL,
  recommended_action_th  VARCHAR(500) NOT NULL,
  routed_to              VARCHAR(200) NULL,
  rule_version           VARCHAR(20)  NOT NULL,
  created_at             DATETIME(3)  NOT NULL,
  KEY ix_flags_date (created_at),
  KEY ix_flags_group (flag_group, created_at),
  CONSTRAINT fk_flags_screening FOREIGN KEY (screening_id) REFERENCES screenings (screening_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
