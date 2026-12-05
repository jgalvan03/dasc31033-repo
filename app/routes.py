
from flask import Blueprint, jsonify, render_template, request

from app.data import (
    METRICS,
    get_stations,
    get_summary,
    get_timeseries,
    get_scatter
)

main = Blueprint("main", __name__)


@main.route("/")
def index():
    return render_template(
        "index.html",
        stations=get_stations(),
        metrics=METRICS
    )


@main.route("/api/summary")
def summary():
    station = request.args.get("station", "Coastal")

    if station not in get_stations():
        return jsonify({"error": "Invalid station"}), 400

    return jsonify(get_summary(station))


@main.route("/api/timeseries")
def timeseries():
    station = request.args.get("station", "Coastal")
    metric = request.args.get("metric", "temperature")

    if station not in get_stations():
        return jsonify({"error": "Invalid station"}), 400

    if metric not in METRICS:
        return jsonify({"error": "Invalid metric"}), 400

    return jsonify(get_timeseries(station, metric))


@main.route("/api/scatter")
def scatter():
    station = request.args.get("station", "Coastal")

    if station not in get_stations():
        return jsonify({"error": "Invalid station"}), 400

    return jsonify(get_scatter(station))


@main.route("/health")
def health():
    return jsonify({"status": "healthy"})

