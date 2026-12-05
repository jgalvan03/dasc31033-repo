# dasc31033-repo
Project Member: Joel Galvan

# Environmental Data Explorer

## Project Overview

The Environmental Data Explorer is a web application built using Python and Flask to display various environmental data using graphs, charts and stats.

This app can be used to compare temperature, rainfall, humidity, air quality and carbon dioxide levels of three different environments: coastal, mountain and desert, represented by three simulated monitoring stations.

Note: The data used in this application has been artificially created to illustrate the features of the app and does not correspond to real environmental data.

## Technologies Used

- Python
- Flask
- HTML and CSS
- JavaScript
- Chart.js
- CSV dataset
- Docker
- Terraform
- GitHub

## Application Features

- Interactive environmental dashboard
- Three selectable monitoring stations
- Five environmental measurement categories
- Average measurement summaries
- Interactive time-series chart
- Temperature versus rainfall scatter plot
- Responsive web interface

## Project Structure

```text
env-infographic/
├── app/
│   ├── __init__.py
│   ├── data.py
│   ├── routes.py
│   ├── static/
│   │   ├── app.js
│   │   └── style.css
│   └── templates/
│       └── index.html
├── data/
│   └── environmental_data.csv
├── scripts/
│   └── generate_data.py
├── terraform/
│   ├── azure/
│   │   └── main.tf
│   ├── aws/
│   │   └── main.tf
│   └── gcp/
│       └── main.tf
├── .dockerignore
├── .gitignore
├── Dockerfile
├── requirements.txt
├── wsgi.py
└── README.md
```

## Running the Application Locally

1. Clone the repository.
2. Create and activate a Python virtual environment.
3. Install dependencies:

```bash
pip install -r requirements.txt
```

4. Generate the environmental dataset:

```bash
python scripts/generate_data.py
```

5. Start the application:

```bash
python wsgi.py
```

6. Open http://127.0.0.1:5000 in a web browser.

## Cloud Infrastructure

Terraform configurations are included for three cloud providers:

| Provider | Hosting Service | Status |
|---|---|---|
| Google Cloud Platform | Cloud Run | Terraform written |
| Amazon Web Services | App Runner | Terraform written |
| Microsoft Azure | Container Apps | Terraform written |

The configuration describes what is required to host the containerized application. To publish the container image and deploy the application to a cloud, other things have to be configured.

## Docker

A Dockerfile is included to facilitate containerization of the Flask application so that it may be deployed to multiple cloud environments.

## Project Purpose

This project implements the creation of a lightweight web application, visualization of environmental data, use of version control, Docker for containerization and use of Terraform to manage infrastructure as code.

## Live Application

The Environmental Data Explorer was successfully deployed to Microsoft Azure using Azure Container Apps.

**Live URL:** https://environmental-dashboard.victoriousground-daaa820c.westus2.azurecontainerapps.io

**Deployment Region:** West US 2

**Container Platform:** Azure Container Apps

**Container Registry:** Azure Container Registry