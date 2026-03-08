param containerapps_feedbackforge_dashboard_name string = 'feedbackforge-dashboard'
param location string = resourceGroup().location
param acr string = 'feedbackforgeacr'
param subscription string
param aca_environment string = 'feedbackforge-env-dev'
param managedEnvironments_feedackforge_env_prod_externalid string = '/subscriptions/${subscription}/resourceGroups/${resourceGroup().name}/providers/Microsoft.App/managedEnvironments/${aca_environment}'

resource containerapps_feedbackforge_dashboard_name_resource 'Microsoft.App/containerapps@2025-02-02-preview' = {
  name: containerapps_feedbackforge_dashboard_name
  location: location
  kind: 'containerapps'
  identity: {
    type: 'None'
  }
  properties: {
    managedEnvironmentId: managedEnvironments_feedackforge_env_prod_externalid
    environmentId: managedEnvironments_feedackforge_env_prod_externalid
    workloadProfileName: 'Consumption'
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        targetPort: 3000
        exposedPort: 0
        transport: 'Auto'
        traffic: [
          {
            weight: 100
            latestRevision: true
          }
        ]
        allowInsecure: false
        stickySessions: {
          affinity: 'none'
        }
      }
      registries: [
        {
          server: '${acr}.azurecr.io'
          identity: 'system-environment'
        }
      ]
      identitySettings: []
      maxInactiveRevisions: 100
    }
    template: {
      containers: [
        {
          image: '${acr}.azurecr.io/${containerapps_feedbackforge_dashboard_name}:latest'
          imageType: 'ContainerImage'
          name: containerapps_feedbackforge_dashboard_name
          resources: {
            cpu: json('0.5')
            memory: '1Gi'
          }
        }
      ]
      scale: {
        minReplicas: 0
        maxReplicas: 10
        cooldownPeriod: 300
        pollingInterval: 30
      }
    }
  }
}
