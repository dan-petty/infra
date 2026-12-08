# Role: `dan_petty.infra.k3s_server`

Installs and configures a K3s control-plane server node with a kubelet config drop-in and API server audit policy. Consumers supply `k3s_version`, `k3s_server_host`, and optional `k3s_tls_sans` in inventory variables.
