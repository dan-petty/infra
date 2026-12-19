# Proposal: #590

## Why
The private defaults would add response headers to each platform application (#590).

## What Changes
The private Gateway sets no response header. The change fits one pull request.

## Capabilities
- Modified: `k8s-agentgateway-bases`.

## Impact
No route uses the private Gateway for traffic yet.

## Feasibility
The rendered base of v0.41.0 sets `Permissions-Policy` with `microphone=()`, and a test route through it in `dan-petty/homelab` got that header.

## Existing Tool Considered
The `ResponseHeaderModifier` filter of the Gateway API. This deletes the default headers.
