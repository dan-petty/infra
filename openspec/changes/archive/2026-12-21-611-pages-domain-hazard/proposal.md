# Proposal: #611

## Why

With provider `integrations/github` 6.13.0, an apply that changes `https_enforced` or `build_type` of a
Pages site and not its `cname` removes the custom domain (integrations/terraform-provider-github#3752).
The module does not say so.

## What Changes

The README of `tf/modules/github-repository` and the description of `settings` state the hazard and the
safe path. No behavior changes, so the change has no spec delta.

## Capabilities

None.

## Impact

Consumers of the Pages settings read the warning. No resource changes.

## Feasibility

The issue of the provider is open, and 6.13.0 is its newest release (read on 2026-12-21).

## Existing Tool Considered

The fix belongs in the provider. This change is prose only.
