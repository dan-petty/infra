# Design

## Decisions
- **Use one review form.** Each step has a second agent that posts one comment, and a stop with the evidence when the review fails. A step that deletes also compares at least 2 options against a named source first. The form follows the section "Agent Steps" of SECURITY.md of dan-petty/devops-cli, and the retry limit follows the template of `openspec/config.yaml`: 2 retries.
- **State the secret step as a command and a limit.** `devops repos onboard <repository> --plan`, then `--confirm`, seals the stored key and prints 0 characters of it. A new key needs the login of a person at GitHub, and a key that someone printed stays with a person.
- **Name no actor for a pause.** The pause of a generated Application stays until the field is set back to `true`. The ApplicationSet does not care who sets it, and the scenario only proves that the set does not write the field back.
- **Edit the open changes 169, 175 and 239 only for their person steps.** Their issues are closed and they name files that this repository lacks. This change does not archive or delete them.

## Rejected
- **Open one pull request for each file.** Rejected: the owner rule of 2026-12-01 asks one pull request for related edits.
- **Let `devops tf apply` run for an agent.** Rejected: ADR 0046 gives the agent only `devops tf converge`.
