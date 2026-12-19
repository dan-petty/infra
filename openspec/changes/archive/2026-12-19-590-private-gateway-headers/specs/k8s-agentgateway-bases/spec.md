## ADDED Requirements

### Requirement: The private Gateway keeps the headers of the application
The private `Gateway` SHALL set no response header on each of its routes.

#### Scenario: A rendered private base
- **WHEN** `tests/test-agentgateway-bases.sh` builds the private overlay
- **THEN** its policy sets no header
