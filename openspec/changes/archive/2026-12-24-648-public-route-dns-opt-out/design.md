# Design

## Decisions

- `manage_dns` is a field of a route, because the routes are the only list of the hosts.
- The module refuses two routes of one host with different values. One host has one record, so two
  values have no clear meaning.
- The WAF rules and the rate limit rules stay in the zone `zone_id`. A root module that needs edge
  rules in a second zone writes them itself.

## Rejected alternatives

- A field `zone_id` for each route: the API token then needs DNS edit rights on the second zone.
  Cloudflare gives this right for a whole zone, not for one record name. The zone can hold the mail
  records of its domain, so a leak or a wrong plan could change them.
- A second instance of the module for the second zone: it makes a second tunnel, which needs its own
  connector.
