param searchServices_feedbackforge_search_name string = 'feedbackforge-search'
param location string = resourceGroup().location

resource searchServices_feedbackforge_search_name_resource 'Microsoft.Search/searchServices@2025-05-01' = {
  name: searchServices_feedbackforge_search_name
  location: location
  sku: {
    name: 'free'
  }
  properties: {
    replicaCount: 1
    partitionCount: 1
    endpoint: 'https://${searchServices_feedbackforge_search_name}.search.windows.net'
    hostingMode: 'default'
    computeType: 'Default'
    publicNetworkAccess: 'Enabled'
    networkRuleSet: {
      ipRules: []
      bypass: 'None'
    }
    encryptionWithCmk: {
      enforcement: 'Unspecified'
    }
    disableLocalAuth: false
    authOptions: {
      apiKeyOnly: {}
    }
    dataExfiltrationProtections: []
    semanticSearch: 'free'
    upgradeAvailable: 'notAvailable'
  }
}
