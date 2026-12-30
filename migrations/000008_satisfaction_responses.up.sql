-- Public satisfaction survey, reached by a QR code posted in the hospital (not
-- tied to a specific room or doctor). Deliberately carries no patient identity:
-- no line_user_id, no screening_id - these are anonymous by design.
CREATE TABLE satisfaction_responses (
  response_id    VARCHAR(40) NOT NULL PRIMARY KEY,
  overall_score  TINYINT     NOT NULL,
  will_return    BOOLEAN     NOT NULL,
  will_recommend BOOLEAN     NOT NULL,
  submitted_at   DATETIME(3) NOT NULL,
  CONSTRAINT chk_satisfaction_score CHECK (overall_score BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
