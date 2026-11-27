USE traffic_challan_db;
-- Sample data uses fixed IDs for demonstration. Run this file only once on a fresh database.
INSERT INTO OWNER (owner_name, phone, address) VALUES
('Rahul Sharma','9811111111','Delhi'),('Aman Verma','9822222222','Noida'),('Rohit Kumar','9833333333','Gurgaon'),('Priya Singh','9844444444','Delhi'),('Vikas Gupta','9855555555','Faridabad');
INSERT INTO DRIVER (driver_name, phone, address) VALUES
('Rahul Sharma','9911111111','Delhi'),('Aman Verma','9922222222','Noida'),('Rohit Kumar','9933333333','Gurgaon'),('Priya Singh','9944444444','Delhi'),('Vikas Gupta','9955555555','Faridabad');
INSERT INTO OFFICER (officer_name, badge_number, rank_name) VALUES
('Rajesh Mehta','OFF101','Inspector'),('Sunil Yadav','OFF102','Sub Inspector'),('Anita Rao','OFF103','Traffic Officer');
INSERT INTO VIOLATION_TYPE (violation_name, fine_amount, description) VALUES
('Overspeeding',2000,'Driving above speed limit'),('Red Light Violation',1000,'Jumping red light'),('No Helmet',500,'Riding without helmet'),('Wrong Parking',500,'Illegal parking'),('No Seat Belt',1000,'Driving without seat belt'),('Using Mobile',1500,'Using mobile while driving');
INSERT INTO LOCATION (location_name, city, hotspot_score) VALUES
('MG Road Junction','Delhi',85),('ITO Crossing','Delhi',92),('Sector 18 Market','Noida',70),('Cyber City Road','Gurgaon',88),('NH48','Faridabad',60);
INSERT INTO VEHICLE (registration_number, vehicle_type, owner_id) VALUES
('DL8CAF1234','Car',1),('UP16AB4567','Bike',2),('HR26XY9876','Car',3),('DL5CAB2233','Bike',4),('HR29PQ4567','Car',5),('DL3CDE7890','Bike',1);
INSERT INTO LICENSE (license_number, driver_id, issue_date, expiry_date, license_status) VALUES
('DL-10001',1,'2022-01-10','2032-01-10','ACTIVE'),('DL-10002',2,'2021-05-20','2031-05-20','ACTIVE'),('DL-10003',3,'2020-06-15','2030-06-15','ACTIVE'),('DL-10004',4,'2023-02-12','2033-02-12','ACTIVE'),('DL-10005',5,'2022-09-01','2032-09-01','ACTIVE');
INSERT INTO VIOLATION (vehicle_id, driver_id, violation_type_id, location_id, officer_id, violation_date, description, status) VALUES
(1,1,1,1,1,'2026-01-10 09:30:00','Overspeeding','UNPAID'),(2,2,2,2,2,'2026-01-15 10:00:00','Red light violation','UNPAID'),(3,3,2,4,1,'2026-02-02 12:15:00','Red light violation','UNPAID'),(4,4,3,1,3,'2026-02-10 08:20:00','No helmet','UNPAID'),(5,5,1,5,2,'2026-03-05 15:40:00','Overspeeding','UNPAID'),(1,1,2,2,1,'2026-03-12 18:10:00','Red light violation','UNPAID'),(2,2,1,3,3,'2026-04-05 11:30:00','Overspeeding','UNPAID'),(3,3,4,4,2,'2026-04-15 17:00:00','Wrong parking','UNPAID'),(6,1,5,1,1,'2026-05-01 13:00:00','No seat belt','UNPAID'),(5,5,6,5,3,'2026-05-10 20:00:00','Using mobile','UNPAID');
INSERT INTO EVIDENCE (violation_id, evidence_type, file_reference, capture_time, description) VALUES
(1,'CAMERA','camera_001.jpg','2026-01-10 09:30:00','Road camera evidence'),(2,'CAMERA','camera_002.jpg','2026-01-15 10:00:00','Intersection evidence'),(3,'VIDEO','video_003.mp4','2026-02-02 12:15:00','Traffic camera video'),(4,'PHOTO','photo_004.jpg','2026-02-10 08:20:00','Officer photograph'),(5,'CAMERA','camera_005.jpg','2026-03-05 15:40:00','Speed camera evidence');
INSERT INTO CHALLAN (violation_id, challan_number, issue_date, fine_amount, challan_status, due_date) VALUES
(1,'CH-1001','2026-01-10 09:35:00',2000,'UNPAID','2026-02-10'),(2,'CH-1002','2026-01-15 10:05:00',1000,'PAID','2026-02-15'),(3,'CH-1003','2026-02-02 12:20:00',1000,'UNPAID','2026-03-02'),(4,'CH-1004','2026-02-10 08:25:00',500,'PAID','2026-03-10'),(5,'CH-1005','2026-03-05 15:45:00',2000,'UNPAID','2026-04-05'),(6,'CH-1006','2026-03-12 18:15:00',1000,'UNPAID','2026-04-12'),(7,'CH-1007','2026-04-05 11:35:00',2000,'UNPAID','2026-05-05'),(8,'CH-1008','2026-04-15 17:05:00',500,'PAID','2026-05-15'),(9,'CH-1009','2026-05-01 13:05:00',1000,'UNPAID','2026-06-01'),(10,'CH-1010','2026-05-10 20:05:00',1500,'UNPAID','2026-06-10');
INSERT INTO PAYMENT (challan_id, payment_date, amount, payment_method, transaction_reference) VALUES
(2,'2026-01-20 10:00:00',1000,'UPI','TXN-2002'),(4,'2026-02-20 12:00:00',500,'CARD','TXN-2004'),(8,'2026-04-20 09:30:00',500,'UPI','TXN-2008');
UPDATE VIOLATION SET status='PAID' WHERE violation_id IN (2,4,8);

INSERT INTO VIOLATION (vehicle_id, driver_id, violation_type_id, location_id, officer_id, violation_date, description, status) VALUES
(1,1,1,1,1,'2026-06-01 10:00:00','Sample repeat offender entry','UNPAID');
INSERT INTO CHALLAN (violation_id, challan_number, fine_amount, challan_status, due_date) VALUES
(11,'CH-1011',2000,'UNPAID','2026-07-01');
INSERT INTO APPEAL (challan_id, appeal_date, reason, appeal_status, decision) VALUES
(1,'2026-01-15','Incorrect vehicle identification','PENDING',NULL),(3,'2026-02-05','Requesting review of evidence','APPROVED','Fine review approved'),(5,'2026-03-10','Emergency situation','REJECTED','Appeal rejected');
