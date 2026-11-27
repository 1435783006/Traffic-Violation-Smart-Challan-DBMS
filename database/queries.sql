USE traffic_challan_db;
-- Basic listing/search
SELECT * FROM OWNER;
SELECT * FROM VEHICLE;
SELECT * FROM VIOLATION;
SELECT * FROM CHALLAN;
SELECT * FROM CHALLAN WHERE challan_status='UNPAID';
SELECT * FROM VEHICLE WHERE registration_number='DL8CAF1234';

-- JOIN: owner, vehicle, violation, type, challan
SELECT o.owner_name, v.registration_number, vt.violation_name, vi.violation_date,
       c.challan_number, c.fine_amount, c.challan_status
FROM VIOLATION vi
JOIN VEHICLE v ON vi.vehicle_id=v.vehicle_id
JOIN OWNER o ON v.owner_id=o.owner_id
JOIN VIOLATION_TYPE vt ON vi.violation_type_id=vt.violation_type_id
JOIN CHALLAN c ON vi.violation_id=c.violation_id;

-- Repeat offender vehicles
SELECT o.owner_name, v.registration_number, COUNT(vi.violation_id) AS total_violations
FROM OWNER o JOIN VEHICLE v ON o.owner_id=v.owner_id
JOIN VIOLATION vi ON v.vehicle_id=vi.vehicle_id
GROUP BY o.owner_id,o.owner_name,v.vehicle_id,v.registration_number
HAVING COUNT(vi.violation_id)>1;

-- Outstanding fines above Rs 1000
SELECT challan_number,fine_amount,challan_status
FROM CHALLAN WHERE challan_status='UNPAID' AND fine_amount>1000;

-- Violations grouped by month
SELECT MONTH(violation_date) AS month_number, COUNT(*) AS total_violations
FROM VIOLATION GROUP BY MONTH(violation_date) ORDER BY month_number;

-- Hotspot ranking with a window function
SELECT l.location_name, COUNT(vi.violation_id) AS violation_count,
       RANK() OVER(ORDER BY COUNT(vi.violation_id) DESC) AS hotspot_rank
FROM LOCATION l LEFT JOIN VIOLATION vi ON l.location_id=vi.location_id
GROUP BY l.location_id,l.location_name;

-- Monthly payments/collections
SELECT YEAR(payment_date) AS year_number, MONTH(payment_date) AS month_number,
       SUM(amount) AS total_collection
FROM PAYMENT GROUP BY YEAR(payment_date),MONTH(payment_date)
ORDER BY year_number,month_number;

-- Challans with appeals vs those without appeals (UNION set operation)
SELECT challan_id,'HAS APPEAL' AS appeal_group FROM APPEAL
UNION
SELECT challan_id,'NO APPEAL' AS appeal_group FROM CHALLAN
WHERE challan_id NOT IN (SELECT challan_id FROM APPEAL);

-- CTE example
WITH vehicle_counts AS (
  SELECT vehicle_id,COUNT(*) AS total FROM VIOLATION GROUP BY vehicle_id
)
SELECT v.registration_number,vc.total FROM vehicle_counts vc
JOIN VEHICLE v ON vc.vehicle_id=v.vehicle_id WHERE vc.total>=2;

-- Correlated subquery: vehicles with at least 2 violations
SELECT v.registration_number
FROM VEHICLE v
WHERE (SELECT COUNT(*) FROM VIOLATION vi WHERE vi.vehicle_id=v.vehicle_id)>=2;
