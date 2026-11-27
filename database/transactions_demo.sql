USE traffic_challan_db;
-- Demonstration only: this transaction changes a challan status, then rolls back.
-- Choose an existing UNPAID challan ID when running this script.
START TRANSACTION;
UPDATE CHALLAN SET challan_status='UNDER_REVIEW' WHERE challan_id=1;
SELECT challan_id, challan_status FROM CHALLAN WHERE challan_id=1;
SAVEPOINT after_demo_update;
UPDATE CHALLAN SET challan_status='PAID' WHERE challan_id=1;
SELECT challan_id, challan_status FROM CHALLAN WHERE challan_id=1;
ROLLBACK TO SAVEPOINT after_demo_update;
SELECT challan_id, challan_status FROM CHALLAN WHERE challan_id=1;
ROLLBACK; -- Undo the entire demo transaction; original status remains unchanged.

-- Concurrency demo (run manually in two Workbench tabs/sessions):
-- Session A:
-- START TRANSACTION;
-- SELECT * FROM CHALLAN WHERE challan_id=1 FOR UPDATE;
-- Leave the transaction open temporarily.
-- Session B:
-- START TRANSACTION;
-- UPDATE CHALLAN SET challan_status='UNDER_REVIEW' WHERE challan_id=1;
-- This update may wait for Session A's lock.
-- Session A: COMMIT;
-- Session B: commit or rollback after it completes, then verify the status.
