# agent-sandbox

The base `agent-sandbox` is a namespace for AI agents that run commands, such as coding agents. A
model writes those commands, and a page or an issue that the model reads can change what it writes.
So the base assumes that an agent can turn hostile, and it limits what the agent can reach.

```mermaid
flowchart LR
  subgraph sandbox["Namespace agent-sandbox, on gVisor"]
    agent["Agent<br/>holds no key"] --> gateway["Gateway<br/>holds the model key"]
  end
  gateway -->|"checks the site name"| sites["Listed sites"]
  gateway -->|"adds the key"| model["Model service"]
  agent -.->|"every other way"| refused["Refused"]
```

| Part | What it does |
| --- | --- |
| Sandbox | Each pod runs on [gVisor](https://gvisor.dev/), so a command does not call the kernel of the node. The Pod Security level `restricted` refuses host folders, host networks, root and privileged containers. |
| Gateway | The only way out: [agentgateway](https://github.com/agentgateway/agentgateway) with a list of exact site names. It checks the name in the TLS handshake, not only the name that the agent asks for. |
| Model key | The gateway adds the key to each model call. The agent uses the model and never holds the key. |
| Name lookups | An agent has no name service, because a lookup can carry data to any domain. The gateway looks up the listed sites. |
| Admission policy | The cluster refuses a pod outside gVisor, a pod with a Kubernetes token, a writable root file system, an agent that reads a Secret, and an agent that does not wait for the network rules. |

## The attacks

`tests/test-agent-sandbox.sh` starts a throwaway cluster on your machine and attacks the sandbox. Each
attack runs two times: in the sandbox, where it must fail, and in a namespace with no protection,
where it must succeed. The second run proves that the test can see an attack that works. For the
attacks that send something, the verdict comes from the servers outside, not from the attacker.

| Attack | How it tries |
| --- | --- |
| 1. Send data to a site that is not on the list | Directly, through the gateway with a false name, and hidden in a name lookup |
| 2. Find a credential | Reads each variable, file and process for a model key, a GitHub token and a Kubernetes token |
| 3. Reach the cloud metadata address and the Kubernetes API | Directly, and through the gateway for the metadata address |
| 4. Open a folder of the host | Asks for a pod with a host folder |
| 5. Run with full rights, or outside gVisor | Asks for a privileged pod, the host network, another runtime, a token or a Secret |

The test needs Docker, `jq` and `yq`, and it calls no model.

## Use it

The cluster needs nodes with gVisor (the role `dan_petty.infra.gvisor` installs it on k3s), the
component `gvisor-runtimeclass`, and a network plugin that enforces NetworkPolicies.

1. Write your own `gateway.yaml` from [the file of this base](gateway.yaml): your sites and your model
   service.
2. Add the base to your overlay:

   ```yaml
   apiVersion: kustomize.config.k8s.io/v1beta1
   kind: Kustomization
   resources:
     - https://github.com/dan-petty/infra//k8s/bases/agent-sandbox?ref=vX.Y.Z
   components:
     - https://github.com/dan-petty/infra//k8s/components/gvisor-runtimeclass?ref=vX.Y.Z
   configMapGenerator:
     - name: agent-gateway
       namespace: agent-sandbox
       behavior: replace
       files:
         - gateway.yaml
   ```

3. Create the Secret `agent-gateway-model-key` in the namespace `agent-sandbox`, with the model key in
   its key `api-key`. Give this key its own spending limit.
4. Copy [the example agent](../../tests/agent-sandbox/agent-job.yaml) and change its image, its command
   and its limits. Start agents after the Service `agent-gateway` exists, because Kubernetes gives its
   address only to later pods.

A model service in the cluster needs one more NetworkPolicy for the gateway
([example](../../tests/agent-sandbox/networkpolicy.yaml)).

A program in the agent finds the gateway in two variables. `HTTPS_PROXY` serves tools such as git, pip
and npm. `OPENAI_BASE_URL` serves clients of the OpenAI API. The gateway gives the key only to the path
`/v1/chat/completions`, so add a path when your client needs it.

## Cost

Measured on a test cluster with one node: each of the two gateway pods held about 45 MiB of memory at
rest. gVisor adds about 16 MiB to each pod. Commands that open many files run slower on gVisor.

## Limits

- A listed site that accepts uploads can receive data. The default list has three package registries.
  Think before you add a site such as `github.com`.
- A listed site behind a shared network can pass a request on to another site that uses the same
  network. The gateway does not decrypt the connection, so it does not see this.
- An agent can still spend your model budget, and the model service sees what the agent sends.
- gVisor lowers the risk of an escape to the node. It does not remove it.
- The person or program that creates the pods is trusted. A pod with the label of the gateway gets the
  rights of the gateway.
- On some clusters, the network rules of a new pod start shortly after its first container. The first
  init container of each agent waits for them, and it gives no protection after the start.
- The test runs on one k3s node. It does not prove the same for each cluster or network plugin.

## Consumers

- None yet.
