USE traffic_challan_db;
-- Views (safe to rerun by dropping first)
DROP VIEW IF EXISTS unpaid_challans_view;
CREATE VIEW unpaid_challans_view AS
SELECT c.challan_number,c.fine_amount,c.due_date,v.registration_number,o.owner_name,o.phone
FROM CHALLAN c JOIN VIOLATION vi ON c.violation_id=vi.violation_id
JOIN VEHICLE v ON vi.vehicle_id=v.vehicle_id JOIN OWNER o ON v.owner_id=o.owner_id
WHERE c.challan_status='UNPAID';

DROP VIEW IF EXISTS repeat_offenders_view;
CREATE VIEW repeat_offenders_view AS
SELECT v.registration_number,COUNT(vi.violation_id) AS violation_count
FROM VEHICLE v JOIN VIOLATION vi ON v.vehicle_id=vi.vehicle_id
GROUP BY v.vehicle_id,v.registration_number HAVING COUNT(vi.violation_id)>1;

-- Trigger: payment insert marks challan paid (demonstration assumes full-payment policy)
DROP TRIGGER IF EXISTS payment_status_trigger;
DELIMITER $$
CREATE TRIGGER payment_status_trigger AFTER INSERT ON PAYMENT
FOR EACH ROW
BEGIN
  UPDATE CHALLAN SET challan_status='PAID' WHERE challan_id=NEW.challan_id;
END$$
DELIMITER ;

-- Stored procedure: show violations by vehicle registration
DROP PROCEDURE IF EXISTS GetVehicleViolations;
DELIMITER $$
CREATE PROCEDURE GetVehicleViolations(IN reg_no VARCHAR(20))
BEGIN
  SELECT v.registration_number,vi.violation_date,vt.violation_name,
         c.challan_number,c.fine_amount,c.challan_status
  FROM VEHICLE v JOIN VIOLATION vi ON v.vehicle_id=vi.vehicle_id
  JOIN VIOLATION_TYPE vt ON vi.violation_type_id=vt.violation_type_id
  JOIN CHALLAN c ON vi.violation_id=c.violation_id
  WHERE v.registration_number=reg_no;
END$$
DELIMITER ;

-- Try it:
-- SELECT * FROM unpaid_challans_view;
-- SELECT * FROM repeat_offenders_view;
-- CALL GetVehicleViolations('DL8CAF1234');
