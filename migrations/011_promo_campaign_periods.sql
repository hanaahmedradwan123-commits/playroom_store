-- Preserve promo IDs and historical order references. Reuse is by validity period.
ALTER TABLE promo_codes
 DROP INDEX code,
 ADD UNIQUE KEY uq_promo_code_start (code,start_date),
 ADD KEY idx_promo_code_period (code,start_date,end_date);
-- A single transactional write mutex prevents concurrent admin submissions
-- from creating overlapping campaigns, including when no matching code exists.
CREATE TABLE promo_campaign_write_lock (
 lock_id TINYINT PRIMARY KEY CHECK(lock_id=1)
) ENGINE=InnoDB;
INSERT INTO promo_campaign_write_lock(lock_id) VALUES (1);
