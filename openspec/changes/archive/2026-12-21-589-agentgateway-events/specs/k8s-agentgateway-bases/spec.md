## ADDED Requirements

### Requirement: The controller can record its events
The base `agentgateway-controller` SHALL grant the `ServiceAccount` of the controller the verbs `create` and `patch` on core `events` in namespace `agentgateway-system`, and no other permission.

#### Scenario: A rendered controller base
- **WHEN** `tests/test-agentgateway-bases.sh` builds the controller overlay
- **THEN** its `Role` holds one rule for `events`, and its `RoleBinding` names the `ServiceAccount` `agentgateway`
