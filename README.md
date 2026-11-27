# Traffic Violation & Smart Challan Management System

A DBMS capstone demo using MySQL, Python, and MongoDB. It supports owners, vehicles, violations, challans, payments, appeals, analytics, and evidence metadata.


## Folder structure
- `database/schema.sql` - creates database and relational tables
- `database/sample_data.sql` - demo data (run once after schema on a fresh DB)
- `database/queries.sql` - SQL query demonstrations
- `database/advanced.sql` - views, trigger, stored procedure
- `database/transactions_demo.sql` - transaction/savepoint/rollback and concurrency demo
- `app/config.py` - MySQL connection settings
- `app/db.py` - database connection helper
- `app/main.py` - terminal application
- `nosql/evidence.py` - MongoDB evidence metadata menu
- `report/REPORT_TEMPLATE.md` - report outline
- `screenshots/` - place your screenshots here

## MySQL setup (Workbench)
1. Open MySQL Workbench and connect to your local server.
2. Open `database/schema.sql`, execute the full script.
3. Confirm `traffic_challan_db` and its 12 tables exist using `USE traffic_challan_db; SHOW TABLES;`.
4. Open `database/sample_data.sql` and execute it **once only**. It inserts sample records and is not designed to be re-run without resetting the database.
5. Open and execute `database/queries.sql` query-by-query. Some statements are intentionally independent demonstrations.
6. Open `database/advanced.sql` and execute the full script. If Workbench reports a delimiter/procedure error, select the entire script and run it; do not run the procedure body line-by-line.
7. Test the view: `SELECT * FROM unpaid_challans_view;` and `SELECT * FROM repeat_offenders_view;`
8. Test the procedure: `CALL GetVehicleViolations('DL8CAF1234');`

### Optional clean reset (DELETES all project data)
If you want to restart on an empty project database, run:
```sql
DROP DATABASE IF EXISTS traffic_challan_db;
```
Then rerun `schema.sql` and `sample_data.sql` in that order.

## Python setup (VS Code)
1. Install Python if not installed.
2. Open the project folder in VS Code.
3. Open Terminal > New Terminal in the project root.
4. Recommended virtual environment: `python -m venv venv`
5. Activate it on Windows: `venv\Scripts\activate`
6. Install dependencies: `python -m pip install -r requirements.txt`
7. Edit `app/config.py` and replace `CHANGE_ME` with your MySQL password. If MySQL root has no password, use an empty string.
8. Run the main program from the project root: `python app/main.py` (or `py app/main.py` on Windows).

## Main app menu
1. Register owner
2. Register vehicle (requires an existing owner ID)
3. Record violation and generate challan (uses existing vehicle, driver, violation-type, location and officer IDs)
4. View challans
5. Pay challan (full amount only; use a unique transaction reference)
6. File appeal
7. Analytics
8. Search vehicle
9. Exit

## MongoDB setup
1. Ensure the local MongoDB server/service is running.
2. Install packages with `python -m pip install -r requirements.txt`.
3. From the project root run `python nosql/evidence.py`.
4. Add evidence metadata, display documents, and run aggregation.
5. Optionally verify collection `traffic_evidence.evidence` in MongoDB Compass.


## Important demo notes
- This is a student demonstration, not a real enforcement or payment system.
- Sample records use illustrative data.
- The `sample_data.sql` script should be run only once unless the database is reset.
- The Python payment menu accepts only full challan payment in this demo.
- The MongoDB part stores metadata and references only; it does not store image/video files.
