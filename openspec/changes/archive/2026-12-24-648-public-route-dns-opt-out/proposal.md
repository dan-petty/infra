# Proposal: #648

## Why

The module `tf/modules/cloudflare-public-ingress` writes one DNS record for each host, always in the
zone `zone_id` (#648). A host of a second zone thus gets a record in the wrong zone.

## What Changes

The routes get the optional field `manage_dns`, with the default `true`. With `false`, the module
writes the tunnel rule of the host and no DNS record. The owner of the second zone adds one proxied
`CNAME` to the output `tunnel_cname`.

## Capabilities

Modifies `tf-cloudflare-public-ingress`.

## Impact

A root that does not set the field gets the same plan. The change fits one pull request.

## Feasibility

`tofu test` with a mock provider shows the tunnel rule of the host and no DNS record. The plan of
`tf/examples/cloudflare`, as JSON, is equal before and after the change.

## Existing Tool Considered

The provider cloudflare/cloudflare already writes each object. The change adds one field and one
validation to the module, and deletes no code.
