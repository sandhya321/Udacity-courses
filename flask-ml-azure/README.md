# Housing Prediction API

A small Flask API that serves predictions from the supplied scikit-learn
LinearRegression model. `POST /predict` accepts the six model features and
returns predictions as JSON. The service is packaged and tested with `make all`,
checked by GitHub Actions, and deployable to Azure App Service through Azure
Pipelines.

> **Dataset note:** the Boston housing dataset includes a feature tied to
> historical racial segregation. This project is for course and operational
> practice only; do not use its predictions for real housing, lending, or other
> decisions affecting people.

## Project plan and task board

- [Project plan CSV](./project-plan.csv) contains a 12-week quarterly plan and
  Q1–Q4 year plan with effort and difficulty estimates. Open it in Excel, Google
  Sheets, or another spreadsheet application.
- [Trello card CSV](./trello-cards.csv) is a starter backlog organized into
  **To Do**, **In Progress**, and **Done**. A live Trello board has not been
  created because it requires access to your Trello account. Create those three
  lists and copy the rows into cards; then add the board URL here.

## Architecture

```mermaid
flowchart LR
    Dev[Developer] --> GH[GitHub]
    GH --> CI[GitHub Actions: make all]
    GH --> AZP[Azure Pipelines: build and test]
    AZP --> ZIP[Deployment ZIP artifact]
    ZIP --> APP[Azure App Service: Gunicorn and Flask]
    Client -->|POST /predict| APP
    APP --> Model[Pretrained scikit-learn model]
    APP -->|JSON prediction| Client
```

## Run locally

From the repository root, enter the project folder:

```bash
cd flask-ml-azure
python3 -m venv .venv
source .venv/bin/activate
make all
python app.py
```

`make all` installs the requirements, runs Pylint on `app.py`, and runs the
pytest suite. The development server listens on port 5000.

In another terminal, activate the same virtual environment and send a prediction:

```bash
./make_prediction.sh
```

The request must include `CHAS`, `RM`, `TAX`, `PTRATIO`, `B`, and `LSTAT`.
Inputs may be column-oriented JSON (as in the example script) or a list of
records. The response has the form `{"prediction":[...]}`. Invalid or incomplete
input returns HTTP 400 with a JSON error.

## GitHub Actions

[![Python application test with Github Actions](https://github.com/sandhya321/Udacity-courses/actions/workflows/python-ci.yml/badge.svg)](https://github.com/sandhya321/Udacity-courses/actions/workflows/python-ci.yml)

![Passing GitHub Actions build](../github-actions-passing.png)

The repository-root workflow at
[`.github/workflows/python-ci.yml`](../../../../.github/workflows/python-ci.yml)
runs `make all` on pushes and pull requests that touch this project or its
workflow.

## Deploy to Azure App Service

1. Sign in to Azure with `az login` and choose the required subscription.
2. Deploy an App Service from the project directory:

   ```bash
   cd flask-ml-azure
   ./commands.sh YOUR_APP_NAME
   ```

   The command prints the deployed URL. Optionally provide a resource group,
   location, and runtime as additional arguments:

   ```bash
   ./commands.sh YOUR_APP_NAME Azuredevops eastus "PYTHON|3.11"
   ```

3. In Azure DevOps, create a pipeline from this repository and select
   [azure-pipelines.yml](./azure-pipelines.yml).
4. The pipeline YAML uses the Azure Resource Manager service connection named
   `test` and the App Service named `sandhya-housing-api` in resource
   group `Azuredevops`. If your connection or app has a different name, update
   `azureServiceConnection` or `webAppName` in the YAML. Authorize the pipeline
   to use the service connection. Do not put credentials in this repository.
5. Run the pipeline. Pushes and pull requests to `main` or `develop-course-2`
   run the Build stage. Successful direct runs on either branch also deploy the
   ZIP artifact. The App Service startup command is configured as Gunicorn
   serving `app:app`.
6. Test the deployed service by setting its base URL:

   ```bash
   APP_URL=https://YOUR_APP_NAME.azurewebsites.net ./make_predict_azure_app.sh
   ```

Azure configuration and a successful deployment cannot be demonstrated until
the App Service and service connection have been created in your account.
Capture the assignment evidence from your own Azure environment: passing
`make all`, GitHub Actions, Azure Pipeline build/deploy, App Service, prediction
response, and streamed application logs.

## Improvements

For production use, persist the exact training-time preprocessing pipeline
alongside the estimator, add model/data versioning, use a maintained dataset,
and add authenticated health and monitoring endpoints. The included model is
for an educational demonstration, not production decisions. Its serialized
scikit-learn version is older than the pinned runtime version, so scikit-learn
emits a compatibility warning when loading it; retrain and export the model
with the deployment dependency versions before production use.


