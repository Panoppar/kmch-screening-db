-- Unfinished screening, one per LINE user (a true upsert table).
CREATE TABLE screening_drafts (
  line_user_id        VARCHAR(64) NOT NULL PRIMARY KEY,
  pathway             ENUM('whole','targeted') NOT NULL,
  targeted_module     VARCHAR(20) NULL,
  current_step_index  SMALLINT    NOT NULL,
  answers_json        JSON        NOT NULL,
  updated_at          DATETIME(3) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
