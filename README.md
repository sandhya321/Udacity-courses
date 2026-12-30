# Building a CI/CD Pipeline

This project demonstrates Continuous Integration and Continuous Delivery for a
Flask machine learning API. The API serves a pretrained scikit-learn linear
regression model and predicts a housing value from six numerical features.

The project uses:

- Flask and Gunicorn
- GitHub Actions for Continuous Integration
- Azure App Service for application hosting
- Azure Pipelines for build, package, and deployment
- Pylint and Pytest for local and remote validation

## Architectural Diagram

```mermaid
flowchart LR
    Developer[Developer] --> GitHub[GitHub Repository]
    GitHub --> Actions[GitHub Actions]
    Actions --> Tests[Install, Lint, and Test]
    GitHub --> AzurePipelines[Azure Pipelines]
    AzurePipelines --> Package[Deployment ZIP]
    Package --> AppService[Azure App Service]
    Client[API Client] --> AppService
    AppService --> Prediction[Flask Prediction API]
```

## Project Files

- [Flask application](./flask-ml-azure/app.py)
- [Dependencies](./flask-ml-azure/requirements.txt)
- [Makefile](./flask-ml-azure/Makefile)
- [GitHub Actions workflow](./.github/workflows/python-ci.yml)
- [Azure Pipelines configuration](./flask-ml-azure/azure-pipelines.yml)
- [Azure deployment script](./flask-ml-azure/commands.sh)
- [Azure prediction script](./flask-ml-azure/make_predict_azure_app.sh)
- [Project plan](./flask-ml-azure/project-plan.csv)
- [Trello cards](./flask-ml-azure/trello-cards.csv)

## Project Estimate

- **Trello board:** Create a public board with To Do, In Progress, and Done lists,
  then add its URL here.
- **Original and final project plan:** [Project plan CSV](./flask-ml-azure/project-plan.csv)
- The plan includes quarterly and yearly milestones, weekly deliverables,
  estimated hours, and difficulty levels.
- Major backlog cards are available in [trello-cards.csv](./flask-ml-azure/trello-cards.csv).

## API Request

Send a `POST` request to `/predict` with `CHAS`, `RM`, `TAX`, `PTRATIO`, `B`,
and `LSTAT`. The following input can be submitted in column-oriented JSON:

```json
{
  "CHAS": {"0": 0},
  "RM": {"0": 6.575},
  "TAX": {"0": 296.0},
  "PTRATIO": {"0": 15.3},
  "B": {"0": 396.9},
  "LSTAT": {"0": 4.98}
}
```

The API also accepts a list of records. Missing, unknown, non-numeric,
non-finite, or empty payload values return an HTTP 400 JSON error.

## Set Up the Local Environment

```bash
cd flask-ml-azure
python3 -m venv .venv
source .venv/bin/activate
make all
python app.py
```

`make all` installs dependencies, runs Pylint, and runs the Pytest suite.

Run the local prediction in a second terminal:

```bash
cd flask-ml-azure
source .venv/bin/activate
./make_prediction.sh
```

## Continuous Integration

The GitHub Actions workflow runs on pushes and pull requests. It uses Python
3.11 and runs `make install`, `make lint`, and `make test`.

[![Python application test with Github Actions](https://github.com/sandhya321/Udacity-courses/actions/workflows/python-ci.yml/badge.svg)](https://github.com/sandhya321/Udacity-courses/actions/workflows/python-ci.yml)

![Passing GitHub Actions build](./github-actions-passing.png)

### Required CI evidence

Add the following screenshots before final submission:

- Azure Cloud Shell clone and repository setup
- `make all` output showing passing Pylint and Pytest results
- Passing GitHub Actions test run

Store screenshots in `screenshots/` and embed them in this section.

## Continuous Delivery

The deployed application is hosted at:

<https://sandhya-housing-api.azurewebsites.net>

Deploy a Linux Python 3.11 App Service with Azure CLI:

```bash
cd flask-ml-azure
az login
./commands.sh sandhya-housing-api
```

The script uses the existing `Azuredevops` resource group by default and creates
it only if it does not exist. It deploys `app.py`, `requirements.txt`, and the
model directory as a ZIP package. The app and plan are currently in
`Azuredevops`.

Azure Pipelines uses [azure-pipelines.yml](./flask-ml-azure/azure-pipelines.yml)
to test and package the application. Its variables are:

- `azureServiceConnection`: `test` (Azure Resource Manager service connection)
- `webAppName`: `sandhya-housing-api`

Do not commit Azure credentials or service connection secrets.

## Verify the Deployment

Test the root endpoint:

```bash
curl https://sandhya-housing-api.azurewebsites.net/
```

Test the prediction endpoint:

```bash
APP_URL=https://sandhya-housing-api.azurewebsites.net \
  ./flask-ml-azure/make_predict_azure_app.sh
```

The sample request returned:

```json
{"prediction":[30.211093795689862]}
```

### Required delivery evidence

Add the following screenshots before final submission:

- Azure App Service Overview page for `sandhya-housing-api`
- Successful Azure Pipelines build and deployment run
- Prediction request and JSON response in Azure Cloud Shell

## Portfolio Demo

Add a YouTube link for a 1–5 minute, 1080p-or-higher screencast. The video
must show Azure login, Azure Cloud Shell, GitHub Actions, Azure Pipelines,
Azure App Service, and a JSON prediction response.

## Future Improvements

- Retrain and export the model using the deployed scikit-learn version.
- Add a health endpoint and application monitoring.
- Move secrets and deployment settings to a secure variable group or Key Vault.
- Add rollback and deployment-slot support.
- Add model quality, latency, and request-volume metrics.

## App Service Logs

Stream Azure App Service logs from the project directory:

```bash
az webapp log tail \
  --name sandhya-housing-api \
  --resource-group Azuredevops
```

The deployment log should show Gunicorn listening on port 8000 and a successful
prediction request.

The Kudu log endpoint is:

<https://sandhya-housing-api.scm.azurewebsites.net/api/logs/docker>

> **Dataset note:** The Boston housing dataset includes a feature tied to
> historical racial segregation. This project is for DevOps and machine learning
> operations practice only and should not be used for real housing, lending, or
> other decisions affecting people.
