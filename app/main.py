from datetime import date
from db import get_connection


def ask_int(prompt):
    while True:
        try:
            return int(input(prompt))
        except ValueError:
            print("Please enter a whole number.")


def register_owner():
    name = input("Owner name: ").strip()
    phone = input("Phone: ").strip()
    address = input("Address: ").strip()
    if not name:
        print("Name cannot be blank.")
        return
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.execute("INSERT INTO OWNER(owner_name, phone, address) VALUES (%s,%s,%s)", (name, phone or None, address))
        conn.commit()
        print(f"Owner registered. New Owner ID: {cur.lastrowid}")
    except Exception as exc:
        conn.rollback()
        print("Could not register owner:", exc)
    finally:
        cur.close()
        conn.close()


def register_vehicle():
    reg = input("Registration number: ").strip().upper()
    vehicle_type = input("Vehicle type (Car/Bike/Truck/etc): ").strip()
    owner_id = ask_int("Existing Owner ID: ")
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.execute("INSERT INTO VEHICLE(registration_number, vehicle_type, owner_id) VALUES (%s,%s,%s)", (reg, vehicle_type, owner_id))
        conn.commit()
        print(f"Vehicle registered. New Vehicle ID: {cur.lastrowid}")
    except Exception as exc:
        conn.rollback()
        print("Could not register vehicle:", exc)
    finally:
        cur.close()
        conn.close()


def record_violation_and_challan():
    conn = get_connection()
    cur = conn.cursor()
    try:
        vehicle_id = ask_int("Vehicle ID: ")
        driver_id = ask_int("Driver ID (0 if unknown): ")
        type_id = ask_int("Violation Type ID: ")
        location_id = ask_int("Location ID: ")
        officer_id = ask_int("Officer ID: ")
        description = input("Description: ").strip()
        conn.start_transaction()
        cur.execute("SELECT fine_amount FROM VIOLATION_TYPE WHERE violation_type_id=%s", (type_id,))
        type_row = cur.fetchone()
        if type_row is None:
            raise ValueError("Violation type ID does not exist.")
        fine = type_row[0]
        cur.execute("""INSERT INTO VIOLATION
            (vehicle_id, driver_id, violation_type_id, location_id, officer_id, violation_date, description, status)
            VALUES (%s,%s,%s,%s,%s,NOW(),%s,'UNPAID')""",
            (vehicle_id, driver_id if driver_id != 0 else None, type_id, location_id, officer_id, description))
        violation_id = cur.lastrowid
        challan_no = f"CH-{violation_id:04d}-{date.today().strftime('%y%m%d')}"
        cur.execute("""INSERT INTO CHALLAN
            (violation_id, challan_number, fine_amount, challan_status, due_date)
            VALUES (%s,%s,%s,'UNPAID',DATE_ADD(CURDATE(), INTERVAL 30 DAY))""", (violation_id, challan_no, fine))
        conn.commit()
        print(f"Violation recorded (ID {violation_id}); challan {challan_no} generated. Fine: ₹{fine}")
    except Exception as exc:
        conn.rollback()
        print("Operation failed; transaction rolled back:", exc)
    finally:
        cur.close()
        conn.close()


def view_challans():
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute("""SELECT c.challan_id,c.challan_number,v.registration_number,o.owner_name,
                    c.fine_amount,c.challan_status,c.due_date
            FROM CHALLAN c JOIN VIOLATION vi ON c.violation_id=vi.violation_id
            JOIN VEHICLE v ON vi.vehicle_id=v.vehicle_id JOIN OWNER o ON v.owner_id=o.owner_id
            ORDER BY c.challan_id""")
        print("\nID | Challan | Vehicle | Owner | Fine | Status | Due date")
        for row in cur.fetchall():
            print(" | ".join(str(x) for x in row))
    except Exception as exc:
        print("Query failed:", exc)
    finally:
        cur.close()
        conn.close()


def pay_challan():
    conn = get_connection()
    cur = conn.cursor()
    try:
        challan_id = ask_int("Challan ID to pay: ")
        conn.start_transaction()
        cur.execute("SELECT fine_amount, challan_status FROM CHALLAN WHERE challan_id=%s FOR UPDATE", (challan_id,))
        row = cur.fetchone()
        if not row:
            print("Challan not found.")
            conn.rollback()
            return
        fine, status = row
        if status == "PAID":
            print("This challan is already paid.")
            conn.rollback()
            return
        amount = float(input(f"Full amount due is ₹{fine}. Enter payment amount: "))
        if amount != float(fine):
            print("For this demo, full payment is required. Transaction cancelled.")
            conn.rollback()
            return
        method = input("Method (UPI/CARD/CASH): ").strip().upper()
        ref = input("Unique transaction reference (e.g. DEMO-1001): ").strip()
        cur.execute("INSERT INTO PAYMENT(challan_id, amount, payment_method, transaction_reference) VALUES (%s,%s,%s,%s)", (challan_id, amount, method, ref))
        cur.execute("UPDATE CHALLAN SET challan_status='PAID' WHERE challan_id=%s", (challan_id,))
        cur.execute("UPDATE VIOLATION SET status='PAID' WHERE violation_id=(SELECT violation_id FROM CHALLAN WHERE challan_id=%s)", (challan_id,))
        conn.commit()
        print("Payment recorded and challan marked PAID.")
    except Exception as exc:
        conn.rollback()
        print("Payment failed; rolled back:", exc)
    finally:
        cur.close()
        conn.close()


def file_appeal():
    challan_id = ask_int("Challan ID: ")
    reason = input("Appeal reason: ").strip()
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute("SELECT challan_status FROM CHALLAN WHERE challan_id=%s", (challan_id,))
        if cur.fetchone() is None:
            print("Challan not found.")
            return
        cur.execute("INSERT INTO APPEAL(challan_id, reason, appeal_status) VALUES (%s,%s,'PENDING')", (challan_id, reason))
        conn.commit()
        print("Appeal submitted with PENDING status.")
    except Exception as exc:
        conn.rollback()
        print("Appeal could not be submitted:", exc)
    finally:
        cur.close()
        conn.close()


def vehicle_search():
    registration = input("Vehicle registration number: ").strip().upper()
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute("""SELECT v.registration_number,v.vehicle_type,o.owner_name,o.phone
            FROM VEHICLE v JOIN OWNER o ON v.owner_id=o.owner_id
            WHERE v.registration_number=%s""", (registration,))
        row = cur.fetchone()
        print("Vehicle details:", row if row else "No matching vehicle found.")
    except Exception as exc:
        print("Search failed:", exc)
    finally:
        cur.close()
        conn.close()


def analytics():
    options = {
        "1": ("Repeat offender vehicles", """SELECT v.registration_number,o.owner_name,COUNT(*) AS violations
            FROM VIOLATION vi JOIN VEHICLE v ON vi.vehicle_id=v.vehicle_id
            JOIN OWNER o ON v.owner_id=o.owner_id
            GROUP BY v.vehicle_id,v.registration_number,o.owner_name HAVING COUNT(*)>1"""),
        "2": ("Unpaid challans", "SELECT challan_number,fine_amount,due_date FROM CHALLAN WHERE challan_status='UNPAID' ORDER BY fine_amount DESC"),
        "3": ("Hotspot locations", """SELECT l.location_name,COUNT(vi.violation_id) AS violations
            FROM LOCATION l LEFT JOIN VIOLATION vi ON l.location_id=vi.location_id
            GROUP BY l.location_id,l.location_name ORDER BY violations DESC"""),
        "4": ("Monthly collection", """SELECT YEAR(payment_date),MONTH(payment_date),SUM(amount)
            FROM PAYMENT GROUP BY YEAR(payment_date),MONTH(payment_date) ORDER BY 1,2"""),
    }
    print("1. Repeat offenders\n2. Unpaid challans\n3. Location hotspots\n4. Monthly collections")
    choice = input("Choose report: ").strip()
    if choice not in options:
        print("Invalid choice.")
        return
    title, query = options[choice]
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute(query)
        print(f"\n--- {title} ---")
        rows = cur.fetchall()
        if not rows:
            print("No records found.")
        for row in rows:
            print(row)
    except Exception as exc:
        print("Analytics failed:", exc)
    finally:
        cur.close()
        conn.close()


def main():
    menu = {
        "1": ("Register owner", register_owner),
        "2": ("Register vehicle", register_vehicle),
        "3": ("Record violation and generate challan", record_violation_and_challan),
        "4": ("View challans", view_challans),
        "5": ("Pay challan", pay_challan),
        "6": ("File appeal", file_appeal),
        "7": ("Analytics", analytics),
        "8": ("Search vehicle", vehicle_search),
        "9": ("Exit", None),
    }
    while True:
        print("\n===== TRAFFIC VIOLATION & SMART CHALLAN SYSTEM =====")
        for key, (label, _) in menu.items():
            print(f"{key}. {label}")
        choice = input("Enter choice: ").strip()
        if choice == "9":
            print("Goodbye.")
            break
        action = menu.get(choice, (None, None))[1]
        if action is None:
            print("Invalid menu choice.")
            continue
        try:
            action()
        except mysql.connector.Error as exc:
            print("Database connection/operation error:", exc)
        except Exception as exc:
            print("Unexpected error:", exc)


if __name__ == "__main__":
    main()
