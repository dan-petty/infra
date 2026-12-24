# Tasks

## 1. DNS opt-out

Kind: behavior.

- [x] 1.1 Add the failing runs for a host with `manage_dns = false` and for one host with two values
  - Verification: `$ tests/test-cloudflare-public-ingress-module.sh`
- [x] 1.2 Add the field, the validation and the filter of the DNS records
  - Verification: `$ tests/test-cloudflare-public-ingress-module.sh`

## 2. Documents

Kind: documents.

- [x] 2.1 Describe a host in a second DNS zone in the README of the module
  - Verification: `$ grep -n "second DNS zone" tf/modules/cloudflare-public-ingress/README.md`
