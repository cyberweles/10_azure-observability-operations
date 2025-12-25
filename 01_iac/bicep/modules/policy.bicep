targetScope = 'subscription'

@description('Project short name, used in naming')
param projectName string

@description('Environment name, e.g. dev')
param environment string

// @description('Required tag names enforced by policy')
// param requiredTagNames array

@description('Policy assignment name (subscription scope)')
param policyAssignmentName string

var policyDefName = 'pd-required-tags-${projectName}-${environment}'

resource reqTagsDef 'Microsoft.Authorization/policyDefinitions@2021-06-01' = {
  name: policyDefName
  properties: {
    policyType: 'Custom'
    mode: 'Indexed'
    displayName: 'Require tags (${projectName}/${environment})'
    description: 'Deny resources that do not have all required tags.'
    policyRule: {
      if: {
        allOf: [
          {
            field: 'type'
            notEquals: 'Microsoft.Resources/subscriptions/resourceGroups'
          }
          {
            field: 'tags.environment'
            exists: 'false'
          }
        ]
      }
      then: {
        effect: 'deny'
      }
    }
  }
}

resource reqTagsAssign 'Microsoft.Authorization/policyAssignments@2022-06-01' = {
  name: policyAssignmentName
  properties: {
    displayName: 'Require tags (${projectName}/${environment})'
    policyDefinitionId: reqTagsDef.id
  }
}

output assignmentId string = reqTagsAssign.id
output policyDefinitionId string = reqTagsDef.id

