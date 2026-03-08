param redisEnterprise_feedbackforge_cache_name string = 'feedbackforge-semantic-cache'
param location string = resourceGroup().location

resource redisEnterprise_feedbackforge_cache_name_resource 'Microsoft.Cache/redisEnterprise@2025-05-01-preview' = {
  name: redisEnterprise_feedbackforge_cache_name
  location: location
  sku: {
    name: 'Balanced_B0'
  }
  kind: 'v2'
  identity: {
    type: 'None'
  }
  properties: {
    minimumTlsVersion: '1.2'
    highAvailability: 'Enabled'
  }
}

resource redisEnterprise_feedbackforge_cache_name_default 'Microsoft.Cache/redisEnterprise/databases@2025-05-01-preview' = {
  parent: redisEnterprise_feedbackforge_cache_name_resource
  name: 'default'
  properties: {
    clientProtocol: 'Encrypted'
    port: 10000
    clusteringPolicy: 'EnterpriseCluster'
    evictionPolicy: 'NoEviction'
    modules: [
      {
        name: 'RedisBloom'
      }
      {
        name: 'RedisTimeSeries'
      }
      {
        name: 'RedisJSON'
      }
      {
        name: 'RediSearch'
      }
    ]
    persistence: {
      aofEnabled: false
      rdbEnabled: false
    }
    deferUpgrade: 'NotDeferred'
    accessKeysAuthentication: 'Enabled'
  }
}

resource redisEnterprise_feedbackforge_cache_name_default_05f9dbf8_3e61_43a5_8ae6_a57ece430f3e 'Microsoft.Cache/redisEnterprise/databases/accessPolicyAssignments@2025-05-01-preview' = {
  parent: redisEnterprise_feedbackforge_cache_name_default
  name: '05f9dbf8-3e61-43a5-8ae6-a57ece430f3e'
  properties: {
    accessPolicyName: 'default'
    user: {
      objectId: '05f9dbf8-3e61-43a5-8ae6-a57ece430f3e'
    }
  }
  dependsOn: [
    redisEnterprise_feedbackforge_cache_name_resource
  ]
}
