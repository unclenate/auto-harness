<!--
Copyright 2026 Nate DiNiro <UncleNate@gmail.com>
SPDX-License-Identifier: MIT OR Apache-2.0
Part of auto-harness — see LICENSE-MIT and LICENSE-APACHE at repository root.
-->

# Wave 1 review record

**Status: admitted.** The maintainer (@unclenate) admitted all 157 nominated actions on 2026-12-16, as a
whole list and with none struck. An assistant nominated them; the maintainer did not rule on each one
separately.

On the same day each action was checked against AWS's Service Authorization Reference: all 157 exist, with
the access level recorded here. The snapshot is [`wave-1-snapshot.tsv`](wave-1-snapshot.tsv) (every action of
the 23 services, with its level), SHA-256 `20e377b942f565ba4f18bf19f2c1beab96ae37893001a9b71c645f53492c2b36`.

## How the review works

Everything outside the read set is denied already, so only an admission needs a
person's decision. The assistant nominates a short list; the person admits it, strikes
lines from it, or rejects it, by service or as a whole. The other 1,228 undecided
candidates stay denied and can be nominated later when a project needs one.

## What was nominated, and why

An action is here if it returns names, settings, status, or metrics that help someone
inventory, assess, or troubleshoot a project, and does not return stored content,
secrets, personal data, or code.

Each action's response fields were scanned on 2026-12-16 against the API models AWS
publishes in `boto/botocore`, for fields marked sensitive and for telling names
(secret, password, environment, user data, headers). Two nominations were dropped on
that evidence. **The scan has a blind spot:** it sees field names, not the contents of a
free-form map or a policy document, and anyone can put a secret in a tag or a
description. It is a screen, not proof.

### `bedrock` (10)

`ListFoundationModels`, `GetFoundationModel`, `GetFoundationModelAvailability`, `ListGuardrails`, `ListInferenceProfiles`, `ListKnowledgeBases`, `ListAgents`, `ListCustomModels`, `ListProvisionedModelThroughputs`, `GetModelInvocationLoggingConfiguration`

### `cloudfront` (5)

`ListCachePolicies`, `ListOriginAccessControls`, `ListFunctions`, `ListInvalidations`, `GetMonitoringSubscription`

### `cloudwatch` (7)

`DescribeAlarms`, `DescribeAlarmHistory`, `DescribeAlarmsForMetric`, `ListMetrics`, `GetMetricStatistics`, `GetMetricData`, `ListDashboards`

### `cognito-identity` (3)

`ListIdentityPools`, `DescribeIdentityPool`, `GetIdentityPoolRoles`

### `cognito-idp` (7)

`ListUserPools`, `DescribeUserPool`, `ListUserPoolClients`, `ListGroups`, `ListIdentityProviders`, `ListResourceServers`, `GetUserPoolMfaConfig`

### `dynamodb` (7)

`ListTables`, `DescribeTable`, `DescribeContinuousBackups`, `DescribeTimeToLive`, `ListBackups`, `ListTagsOfResource`, `DescribeLimits`

### `ec2` (32)

`DescribeRegions`, `DescribeAvailabilityZones`, `DescribeAccountAttributes`, `DescribeInstances`, `DescribeInstanceStatus`, `DescribeInstanceTypes`, `DescribeVpcs`, `DescribeVpcAttribute`, `DescribeSubnets`, `DescribeRouteTables`, `DescribeInternetGateways`, `DescribeNatGateways`, `DescribeSecurityGroups`, `DescribeSecurityGroupRules`, `DescribeNetworkAcls`, `DescribeNetworkInterfaces`, `DescribeVpcEndpoints`, `DescribeVpcPeeringConnections`, `DescribeTransitGatewayAttachments`, `DescribeAddresses`, `DescribeVolumes`, `DescribeVolumeStatus`, `DescribeSnapshots`, `DescribeImages`, `DescribeFlowLogs`, `DescribeLaunchTemplates`, `DescribeTags`, `GetEbsEncryptionByDefault`, `GetEbsDefaultKmsKeyId`, `GetSnapshotBlockPublicAccessState`, `GetImageBlockPublicAccessState`, `GetInstanceMetadataDefaults`

### `ecr` (6)

`DescribeRepositories`, `DescribeImages`, `ListImages`, `GetLifecyclePolicy`, `DescribeImageScanFindings`, `GetRegistryScanningConfiguration`

### `ecs` (11)

`ListClusters`, `DescribeClusters`, `ListServices`, `ListTasks`, `ListTaskDefinitions`, `ListTaskDefinitionFamilies`, `ListServiceDeployments`, `DescribeServiceDeployments`, `ListContainerInstances`, `DescribeContainerInstances`, `DescribeCapacityProviders`

### `events` (4)

`ListEventBuses`, `ListRules`, `DescribeRule`, `ListArchives`

### `firehose` (1)

`ListDeliveryStreams`

### `iam` (11)

`GetAccountSummary`, `ListAccountAliases`, `GetAccountPasswordPolicy`, `ListRoles`, `GetRole`, `ListAttachedRolePolicies`, `ListRolePolicies`, `ListPolicies`, `GetPolicy`, `ListOpenIDConnectProviders`, `GetOpenIDConnectProvider`

### `kms` (4)

`ListKeys`, `ListAliases`, `DescribeKey`, `GetKeyRotationStatus`

### `lambda` (10)

`GetAccountSettings`, `GetFunctionConcurrency`, `ListEventSourceMappings`, `ListAliases`, `ListLayers`, `ListTags`, `GetPolicy`, `GetFunctionUrlConfig`, `ListFunctionUrlConfigs`, `ListProvisionedConcurrencyConfigs`

### `logs` (3)

`DescribeLogGroups`, `DescribeLogStreams`, `DescribeMetricFilters`

### `s3` (14)

`ListAllMyBuckets`, `GetBucketLocation`, `GetBucketVersioning`, `GetBucketPublicAccessBlock`, `GetAccountPublicAccessBlock`, `GetEncryptionConfiguration`, `GetLifecycleConfiguration`, `GetBucketTagging`, `GetBucketPolicyStatus`, `GetBucketOwnershipControls`, `GetBucketLogging`, `GetBucketNotification`, `GetReplicationConfiguration`, `GetBucketCORS`

### `secretsmanager` (1)

`ListSecrets`

### `ses` (4)

`ListConfigurationSets`, `GetSendQuota`, `GetSendStatistics`, `GetIdentityDkimAttributes`

### `sns` (3)

`ListTopics`, `GetTopicAttributes`, `ListTagsForResource`

### `sqs` (5)

`ListQueues`, `GetQueueAttributes`, `GetQueueUrl`, `ListDeadLetterSourceQueues`, `ListQueueTags`

### `ssm` (5)

`DescribeParameters`, `DescribeInstanceInformation`, `DescribeInstancePatchStates`, `ListComplianceSummaries`, `DescribeMaintenanceWindows`

### `sso` (3)

`ListInstances`, `ListPermissionSets`, `DescribePermissionSet`

### `sts` (1)

`GetCallerIdentity`

## Worth knowing about the admitted actions

| Action | What it can reveal |
| --- | --- |
| `secretsmanager:ListSecrets`, `ssm:DescribeParameters` | Names and descriptions of secrets and parameters, never values |
| `iam:ListRoles`, `iam:GetRole` | Each role's trust policy |
| `lambda:GetPolicy`, `sqs:GetQueueAttributes`, `sns:GetTopicAttributes` | Resource policies |
| `cognito-idp:DescribeUserPool` | Message templates and a reply-to address |
| `cognito-idp:ListUserPoolClients` | Client identifiers, which AWS marks sensitive; not client secrets |
| `ssm:DescribeInstanceInformation`, `ec2:DescribeNetworkInterfaces` | Internal addresses |

## Useful-looking actions left out

| Action | Why |
| --- | --- |
| `lambda:ListFunctions`, `lambda:GetFunctionConfiguration`, `lambda:ListVersionsByFunction` | Return environment variables |
| `ecs:DescribeTaskDefinition`, `ecs:DescribeTasks` | Return container environment variables |
| `ecs:DescribeServices` | Log driver options can carry a token |
| `cloudfront:ListDistributions`, `cloudfront:GetDistribution`, `cloudfront:GetDistributionConfig` | Return custom origin header values, often a shared secret |
| `ec2:DescribeVpnConnections` | Returns tunnel pre-shared keys |
| `ec2:DescribeLaunchTemplateVersions`, `ec2:GetLaunchTemplateData` | Return user data |
| `cognito-idp:DescribeUserPoolClient`, `cognito-idp:ListUserPoolClientSecrets` | Return client secrets |
| `cognito-idp:DescribeIdentityProvider` | Provider details map can hold a client secret (from the API's documentation; the scan cannot see it) |
| `cognito-idp:ListUsers`, `sns:ListSubscriptions` | Personal data: user attributes, subscriber addresses |
| `ssm:GetParameterHistory`, `ssm:GetAccessToken`, `cognito-identity:GetOpenIdToken` | Return parameter values, credentials, a token |
| `ssm:ListCommands`, `events:ListTargetsByRule` | Return command parameters and target input |
| `logs:DescribeSubscriptionFilters` | Destination headers and authentication settings |

Seven of these were added to the deny set on 2026-12-20, with one other action, because
their responses contain a credential, token, secret, or pre-shared key by design:
`ssm:GetAccessToken`, `ssm:GetParameterHistory`, `cognito-identity:GetOpenIdToken`,
`cognito-identity:GetOpenIdTokenForDeveloperIdentity`,
`cognito-idp:ListUserPoolClientSecrets`, `cognito-idp:DescribeUserPoolClient`,
`ec2:DescribeVpnConnections`, and `ec2:GetVpnConnectionDeviceSampleConfiguration`.

The rest are not in the deny set, because a project may have a sound reason to admit
one: a function list is useful even though it carries environment variables. Under the
action ceiling they are denied anyway. Under the service ceiling they are denied only
implicitly.

The cost is real: with these left out, an assistant cannot list Lambda functions,
CloudFront distributions, or read an ECS service. A project that needs one should get
the answer from its infrastructure code, or admit the action itself and record why.

`sso-oauth` has no List or Read action to nominate.
