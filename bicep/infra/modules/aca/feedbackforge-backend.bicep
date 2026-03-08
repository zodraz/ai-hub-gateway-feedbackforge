param containerapps_feedbackforge_backend_name string = 'feedbackforge-backend'
param location string = resourceGroup().location
param acr string = 'feedbackforgeacr'
param subscription string
param aca_environment string = 'feedbackforge-env-dev'
param managedEnvironments_feedackforge_env_prod_externalid string = '/subscriptions/${subscription}/resourceGroups/${resourceGroup().name}/providers/Microsoft.App/managedEnvironments/${aca_environment}'

resource containerapps_feedbackforge_backend_name_resource 'Microsoft.App/containerapps@2025-02-02-preview' = {
  name: containerapps_feedbackforge_backend_name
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
        targetPort: 8081
        exposedPort: 0
        transport: 'Auto'
        traffic: [
          {
            weight: 100
            latestRevision: true
          }
        ]
        allowInsecure: false
        clientCertificateMode: 'Ignore'
        stickySessions: {
          affinity: 'sticky'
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
          image: '${acr}.azurecr.io/${containerapps_feedbackforge_backend_name}:latest'
          imageType: 'ContainerImage'
          name: containerapps_feedbackforge_backend_name
          env: [
            {
              name: 'AZURE_OPENAI_ENDPOINT'
              value: 'https://feedbackforge-resource.cognitiveservices.azure.com/'
            }
            {
              name: 'AZURE_OPENAI_KEY'
              value: '5de8SY7aafnGjCqLV1TVqlVJZJNK92edIu36zo6oCRcda8fnc8URJQQJ99BLACfhMk5XJ3w3AAAAACOGJkle'
            }
            {
              name: 'AZURE_AI_MODEL_DEPLOYMENT_NAME'
              value: 'gpt-5.1-chat'
            }
          ]
          resources: {
            cpu: json('0.5')
            memory: '1Gi'
          }
          probes: [
            {
              type: 'Liveness'
              failureThreshold: 3
              periodSeconds: 10
              successThreshold: 1
              tcpSocket: {
                port: 8081
              }
              timeoutSeconds: 5
            }
            {
              type: 'Readiness'
              failureThreshold: 48
              periodSeconds: 5
              successThreshold: 1
              tcpSocket: {
                port: 8081
              }
              timeoutSeconds: 5
            }
            {
              type: 'Startup'
              failureThreshold: 240
              initialDelaySeconds: 1
              periodSeconds: 1
              successThreshold: 1
              tcpSocket: {
                port: 8081
              }
              timeoutSeconds: 3
            }
          ]
        }
      ]
      scale: {
        minReplicas: 0
        maxReplicas: 10
        cooldownPeriod: 300
        pollingInterval: 30
      }
      volumes: []
    }
  }
}
