from datetime import datetime
from pymongo import MongoClient

client = MongoClient("mongodb://localhost:27017", serverSelectionTimeoutMS=3000)
db = client["traffic_evidence"]
collection = db["evidence"]


def add_document():
    violation_id = int(input("MySQL Violation ID: "))
    evidence_type = input("Evidence type (CAMERA/VIDEO/PHOTO): ").strip().upper()
    camera_id = input("Camera/officer reference: ").strip()
    tags_text = input("Tags separated by commas: ").strip()
    file_reference = input("Evidence filename/reference: ").strip()
    doc = {
        "violation_id": violation_id,
        "evidence_type": evidence_type,
        "camera_or_officer_ref": camera_id,
        "tags": [tag.strip() for tag in tags_text.split(",") if tag.strip()],
        "file_reference": file_reference,
        "captured_at": datetime.now(),
        "metadata": {"application": "Traffic Violation & Smart Challan Management System", "demo_record": True}
    }
    collection.insert_one(doc)
    print("Evidence metadata inserted into MongoDB.")


def display_documents():
    print("\n--- Evidence Documents ---")
    docs = list(collection.find({}, {"_id": 0}).limit(50))
    if not docs:
        print("Collection is empty.")
    for doc in docs:
        print(doc)


def aggregate_types():
    pipeline = [{"$group": {"_id": "$evidence_type", "count": {"$sum": 1}}}, {"$sort": {"count": -1}}]
    print("\n--- Evidence grouped by type ---")
    for row in collection.aggregate(pipeline):
        print(row)


def main():
    try:
        client.admin.command("ping")
    except Exception as error:
        print("Cannot connect to MongoDB. Ensure MongoDB service is running.")
        print(error)
        return
    while True:
        print("\n===== MONGODB EVIDENCE MENU =====\n1. Add evidence metadata\n2. Display evidence\n3. Aggregate by evidence type\n4. Exit")
        choice = input("Enter choice: ").strip()
        try:
            if choice == "1":
                add_document()
            elif choice == "2":
                display_documents()
            elif choice == "3":
                aggregate_types()
            elif choice == "4":
                break
            else:
                print("Invalid choice.")
        except Exception as error:
            print("Operation failed:", error)
    client.close()


if __name__ == "__main__":
    main()
