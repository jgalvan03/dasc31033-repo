
import csv
import math
import random
from datetime import date

random.seed(42)

OUTPUT_FILE = "data/environmental_data.csv"

stations = {
    "Coastal": {"temp": 20, "rain": 100, "humidity": 75},
    "Mountain": {"temp": 10, "rain": 60, "humidity": 55},
    "Desert": {"temp": 25, "rain": 10, "humidity": 25},
}

with open(OUTPUT_FILE, "w", newline="") as file:
    writer = csv.writer(file)

    writer.writerow([
        "date", "station", "temperature",
        "rainfall", "humidity", "aqi", "co2"
    ])

    for station, values in stations.items():
        for year in range(2021, 2024):
            for month in range(1, 13):
                seasonal = math.sin(2 * math.pi * (month - 4) / 12)

                temperature = values["temp"] + 10 * seasonal + random.uniform(-2, 2)
                rainfall = max(0, values["rain"] + 30 * math.sin(month / 12 * 2 * math.pi) + random.uniform(-15, 15))
                humidity = max(10, min(100, values["humidity"] + random.uniform(-10, 10)))
                aqi = random.randint(20, 120)
                co2 = random.randint(400, 430)

                writer.writerow([
                    date(year, month, 1),
                    station,
                    round(temperature, 2),
                    round(rainfall, 2),
                    round(humidity, 2),
                    aqi,
                    co2
                ])

print(f"Dataset created: {OUTPUT_FILE}")
