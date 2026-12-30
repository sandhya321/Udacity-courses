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
- [Azure App Service Bicep template](./flask-ml-azure/infra/app-service.bicep)
- [Azure prediction script](./flask-ml-azure/make_predict_azure_app.sh)
- [Project plan](./flask-ml-azure/project-plan.csv)
- [Original and final project plan workbook](./flask-ml-azure/project-plan-original-final.xlsx)
- [Trello cards](./flask-ml-azure/trello-cards.csv)

## Project Estimate

- **Trello board:** [Flask ML CI/CD](https://trello.com/b/ocglRZIi/flask-ml-ci-cd)
  is public and contains To Do, In Progress, and Done lists with the project
  tasks.
- **Original and final project plan:** [Project plan workbook](./flask-ml-azure/project-plan-original-final.xlsx)
  The original sheet preserves the estimate; the final sheet records current
  completion status and outcomes. The source [CSV](./flask-ml-azure/project-plan.csv)
  is also included.
- The plan includes quarterly and yearly milestones, weekly deliverables,
  estimated hours, and difficulty levels.
- Major backlog cards are available in [trello-cards.csv](./flask-ml-azure/trello-cards.csv).

## Infrastructure and DRY

The Azure CLI script uses named parameters for the app, resource group,
location, and runtime. The Bicep template declares one App Service plan and one
web app, each resource type exactly once, and uses parameters and a shared tags
variable. The Flask API keeps the accepted feature names in one `FEATURES`
tuple, and the pipeline centralizes its settings in variables. The Bicep
template's `workerCount` parameter controls App Service plan capacity. A
resource-loop count is not appropriate here because the deployment provisions
exactly one plan and one app, not a variable-sized collection.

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

### CI evidence

The GitHub Actions badge and passing-build screenshot are included above.
The following screenshots show the local macOS terminal workflow. They are not
Azure Cloud Shell evidence; screenshots from Azure Cloud Shell are still needed
for that rubric item.

![Cloning the Udacity course repository in a local terminal](./cloud%20shell%20clone.png)

![Copying the starter project files into the local project directory](./project%20clone.png)

![Passing local make all output](./makeall.png)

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

![Passing local make all tests and successful prediction response from the deployed Azure app](./prediction%20output.png)

![Azure App Service overview showing the running sandhya-housing-api app](./web%20app.png)

![Successful Azure Pipelines deployment to the App Service](./pipeline.png)

![Successful prediction from Azure Cloud Shell](./cloud%20output.png)

### Delivery evidence

The app is deployed and the prediction endpoint has been verified. The
App Service Overview, successful Azure Pipelines deployment, and Cloud Shell
prediction screenshots are included above.

## Project Demo

[Watch the project demo on YouTube](https://youtu.be/-EM-8W8Ou3M).

## Future Improvements

- Retrain and export the model using the deployed scikit-learn version.
- Add a health endpoint and application monitoring.
- Move secrets and deployment settings to a secure variable group or Key Vault.
- Add rollback and deployment-slot support.
- Add model quality, latency, and request-volume metrics.

The included model was serialized with scikit-learn 1.1.3, while the app uses
scikit-learn 1.5.1. The deployed prediction currently succeeds but emits a
version-compatibility warning. Retrain and export the model with the runtime
dependency versions before using it beyond this educational demo.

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
