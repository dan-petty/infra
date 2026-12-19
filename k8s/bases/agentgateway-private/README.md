# agentgateway-private

The private plane of agentgateway (devops-cli ADR 0078): the `Gateway` `private`, its proxy parameters, the default policy of its routes and its NetworkPolicy. Set the namespace in your overlay.

Install the CRDs and the controller first, as [`agentgateway-public`](../agentgateway-public/README.md) says. Label a namespace `private-ingress-routes: "true"` so that its `HTTPRoute` objects attach. Send the tunnel to `http://private.<namespace>.svc.cluster.local:8080`.

The Gateway sets no response header, so each application keeps its own. A route that needs headers sets them with a `ResponseHeaderModifier` filter.
