-- Where each red flag is routed. Edited by the hospital (a simple UPDATE), no
-- application deploy needed.
CREATE TABLE flag_routes (
  flag_code    VARCHAR(20)  NOT NULL PRIMARY KEY,
  routed_to    VARCHAR(200) NOT NULL,
  updated_at   DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Suggested starting values (src/engine/redFlags.ts suggestedRoute in the backend repo);
-- confirm the real destinations with the hospital.
INSERT INTO flag_routes (flag_code, routed_to) VALUES
  ('CR-C2-5a', 'คลินิกโรคเรื้อรัง'),
  ('CR-C3-2',  'ทีมดูแลต่อเนื่องที่บ้าน');
