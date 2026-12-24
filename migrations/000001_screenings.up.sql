-- One row per submitted screening. Answers and the computed care plan are kept as
-- JSON exactly as scored (never recomputed for an old screening); the columns next
-- to them are copies for reporting and the data warehouse.
CREATE TABLE screenings (
  screening_id      VARCHAR(40)  NOT NULL PRIMARY KEY,
  line_user_id      VARCHAR(64)  NOT NULL,
  submitted_at      DATETIME(3)  NOT NULL,
  form_version      VARCHAR(20)  NOT NULL,
  rule_version      VARCHAR(20)  NOT NULL,
  pathway           ENUM('whole','targeted') NOT NULL,
  targeted_module   VARCHAR(20)  NULL,
  age_years         SMALLINT     NULL,
  sex               VARCHAR(10)  NULL,
  person_type       ENUM('student','staff','general') NULL,
  arrival_route     ENUM('self','employer') NULL,
  employer_name     VARCHAR(200) NULL,
  postal_code       CHAR(5)      NULL,
  plan_time_window  VARCHAR(4)   NOT NULL,
  has_red_flag      TINYINT(1)   NOT NULL DEFAULT 0,
  answers_json      JSON         NOT NULL,
  care_plan_json    JSON         NOT NULL,
  consent_given_at  DATETIME(3)  NOT NULL,
  KEY ix_screenings_user (line_user_id, submitted_at),
  KEY ix_screenings_date (submitted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
