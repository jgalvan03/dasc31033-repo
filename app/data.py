
import csv
from pathlib import Path

DATA_FILE = Path(__file__).parent.parent / "data" / "environmental_data.csv"

METRICS = {
    "temperature": "Temperature (°C)",
    "rainfall": "Rainfall (mm)",
    "humidity": "Humidity (%)",
    "aqi": "Air Quality Index",
    "co2": "CO₂ (ppm)"
}


def load_data():
    """Load environmental measurements from the CSV file."""
    with open(DATA_FILE, newline="", encoding="utf-8") as file:
        return list(csv.DictReader(file))


def get_stations():
    """Return the available monitoring stations."""
    rows = load_data()
    return sorted(set(row["station"] for row in rows))


def get_summary(station):
    """Calculate average measurements for a station."""
    rows = [
        row for row in load_data()
        if row["station"] == station
    ]

    summary = {}

    for metric, label in METRICS.items():
        values = [float(row[metric]) for row in rows]
        summary[metric] = {
            "label": label,
            "average": round(sum(values) / len(values), 2)
        }

    return summary


def get_timeseries(station, metric):
    """Return measurements over time."""
    rows = [
        row for row in load_data()
        if row["station"] == station
    ]

    return {
        "labels": [row["date"] for row in rows],
        "values": [float(row[metric]) for row in rows]
    }


def get_scatter(station):
    """Compare temperature and rainfall."""
    rows = [
        row for row in load_data()
        if row["station"] == station
    ]

    return [
        {
            "x": float(row["temperature"]),
            "y": float(row["rainfall"])
        }
        for row in rows
    ]
