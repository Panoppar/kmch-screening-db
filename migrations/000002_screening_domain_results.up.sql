-- One row per health area shown on the result page (glucose, bp, mood, ...).
CREATE TABLE screening_domain_results (
  screening_id  VARCHAR(40) NOT NULL,
  domain        VARCHAR(30) NOT NULL,
  label_th      VARCHAR(100) NOT NULL,
  tone          ENUM('good','watch','act','info') NOT NULL,
  PRIMARY KEY (screening_id, domain),
  CONSTRAINT fk_sdr_screening FOREIGN KEY (screening_id) REFERENCES screenings (screening_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
