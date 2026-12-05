
const stationSelect = document.getElementById("station");
const metricSelect = document.getElementById("metric");

let timeChart = null;
let scatterChart = null;

async function updateDashboard() {
    const station = stationSelect.value;
    const metric = metricSelect.value;

    try {
        await updateSummary(station);
        await updateTimeChart(station, metric);
        await updateScatterChart(station);
    } catch (error) {
        console.error("Dashboard update failed:", error);
        alert("Unable to load dashboard data. Check the console for details.");
    }
}

async function updateSummary(station) {
    const response = await fetch(`/api/summary?station=${station}`);
    if (!response.ok) throw new Error("Could not load summary");

    const data = await response.json();
    const container = document.getElementById("summary");

    container.innerHTML = "";

    for (const [key, item] of Object.entries(data)) {
        const card = document.createElement("div");
        card.className = "summary-card";

        const heading = document.createElement("h3");
        heading.textContent = item.label;

        const value = document.createElement("p");
        value.textContent = item.average;

        card.append(heading, value);
        container.appendChild(card);
    }
}

async function updateTimeChart(station, metric) {
    const response = await fetch(
        `/api/timeseries?station=${station}&metric=${metric}`
    );
    if (!response.ok) throw new Error("Could not load time series");

    const data = await response.json();

    const label = metricSelect.options[metricSelect.selectedIndex].text;

    if (timeChart) timeChart.destroy();

    timeChart = new Chart(document.getElementById("timeChart"), {
        type: "line",
        data: {
            labels: data.labels,
            datasets: [{
                label: label,
                data: data.values,
                borderColor: "#39845e",
                backgroundColor: "rgba(57, 132, 94, 0.15)",
                fill: true,
                tension: 0.3
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: true,
            plugins: {
                legend: { display: true }
            }
        }
    });
}

async function updateScatterChart(station) {
    const response = await fetch(`/api/scatter?station=${station}`);
    if (!response.ok) throw new Error("Could not load scatter data");

    const data = await response.json();

    if (scatterChart) scatterChart.destroy();

    scatterChart = new Chart(document.getElementById("scatterChart"), {
        type: "scatter",
        data: {
            datasets: [{
                label: "Temperature vs. Rainfall",
                data: data,
                backgroundColor: "#39845e"
            }]
        },
        options: {
            responsive: true,
            scales: {
                x: {
                    title: {
                        display: true,
                        text: "Temperature (°C)"
                    }
                },
                y: {
                    title: {
                        display: true,
                        text: "Rainfall (mm)"
                    }
                }
            }
        }
    });
}

stationSelect.addEventListener("change", updateDashboard);
metricSelect.addEventListener("change", updateDashboard);

updateDashboard();
