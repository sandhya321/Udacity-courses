param appName string
param planName string = '${appName}-plan'
param location string = 'eastus'
param runtimeStack string = 'PYTHON|3.11'
param skuName string = 'B1'
param workerCount int = 1

var resourceTags = {
  project: 'udacity'
  course: 'azure-devops'
}

resource appServicePlan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: planName
  location: location
  kind: 'linux'
  sku: {
    name: skuName
    tier: 'Basic'
    capacity: workerCount
  }
  properties: {
    reserved: true
  }
  tags: resourceTags
}

resource webApp 'Microsoft.Web/sites@2023-12-01' = {
  name: appName
  location: location
  kind: 'app,linux'
  properties: {
    serverFarmId: appServicePlan.id
    httpsOnly: true
  }
  tags: resourceTags
}

resource webAppConfig 'Microsoft.Web/sites/config@2023-12-01' = {
  parent: webApp
  name: 'web'
  properties: {
    linuxFxVersion: runtimeStack
    appCommandLine: 'gunicorn --bind=0.0.0.0 --timeout 600 app:app'
    appSettings: [
      {
        name: 'SCM_DO_BUILD_DURING_DEPLOYMENT'
        value: 'true'
      }
      {
        name: 'ENABLE_ORYX_BUILD'
        value: 'true'
      }
      {
        name: 'WEBSITES_PORT'
        value: '8000'
      }
    ]
  }
}

output appUrl string = 'https://${webApp.properties.defaultHostName}'
