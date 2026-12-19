from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import json


def get_files(source_dir):
    return [f"batches/{f.name}" for f in Path(source_dir).iterdir() if f.is_file()]


def readFromJson(filename):
    with open(filename, 'r') as file:
        return json.load(file)


def is_valid(record):
    if (record["age"] < 18 or record["city"].strip() == "" or any(order < 0 for order in record["orders"])):
        return False
    return True


def writeInNewFile(valid_records, filename):
    newFilePath = Path("clean")/Path(filename).name
    with open(newFilePath, 'w') as file:
        json.dump(valid_records, file, indent=2)


def process_batch(filename):
    data = readFromJson(filename)
    valid_records = []
    rejected = 0
    for record in data:
        if is_valid(record):
            valid_records.append(record)
        else:
            rejected += 1
    writeInNewFile(valid_records, filename)
    return valid_records, rejected


Path("clean").mkdir(exist_ok=True)  # if exists don't create if not do
files = get_files("batches")
with ThreadPoolExecutor(max_workers=6) as threads:
    results = list(threads.map(process_batch, files))
total_rejected = 0
city_orders = {}
for valid_records, rejected in results:
    total_rejected += rejected
    for record in valid_records:
        city = record["city"]
        orders = record["orders"]
        city_orders.setdefault(city, []).extend(orders)
city_avg = {}
for city, orders in city_orders.items():
    city_avg[city] = sum(orders)/len(orders)

report = {"cities": city_avg, "total_rejected": total_rejected}
with open("city_report.json", 'w') as file:
    json.dump(report, file, indent=2)
