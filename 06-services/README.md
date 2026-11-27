# 06 · Services: Stable Networking for Ephemeral Pods

Every Pod gets its own IP, but Pods come and go and their addresses go with them. A **Service** is a stable address in front of a changing set of Pods. Builds on the `web` Deployment from guide 05.

```bash
./06-services/pod-ip-demo.sh          # the problem: replacement Pods get new IPs
./06-services/service-demo.sh         # ClusterIP, EndpointSlices, DNS
```

## ClusterIP

[`service.yaml`](service.yaml): the `selector` picks backing Pods (the same labels as Deployments); `port` is the Service's, `targetPort` the Pods' and must match what the container listens on. No `type` means ClusterIP, reachable only inside the cluster.
The EndpointSlice lists the Pod IPs currently behind it and updates as you scale. Inside the cluster the Service gets DNS: `web` (same namespace) or `web.NAMESPACE.svc.cluster.local`. kube-proxy spreads connections across *ready* Pods
(effectively random in iptables mode, not strict round-robin).

## Outside the cluster

```bash
./06-services/expose-demo.sh          # NodePort web-public on 30080 (kind maps it to localhost; minikube: `minikube service web-public --url`)
```

NodePort also opens a port (30000 to 32767) on every node; LoadBalancer additionally asks the environment for an external load balancer (automatic on clouds, MetalLB on bare metal; `minikube tunnel` locally).

## Ingress

A LoadBalancer per Service is expensive and raw. An **Ingress** routes HTTP(S) to many Services by host and path through one entry point (and can terminate TLS), but only *describes* rules: an **ingress controller** must be running.

```bash
./scripts/install-ingress.sh          # ingress-nginx on kind, or the ingress addon on minikube
./06-services/ingress-demo.sh         # Host: web.example.local -> web; another host -> the default backend
```

Certificates for the host can be automated with cert-manager.

## NetworkPolicy

By default every Pod can talk to every Pod. Once any policy selects a Pod for ingress, everything not explicitly allowed is denied.

```bash
./06-services/netpol-test.sh          # no policy -> default-deny -> allow role=client; it checks the "intruder" is REALLY blocked
```

[`netpol-default-deny.yaml`](netpol-default-deny.yaml) (empty `podSelector` = every Pod), then [`netpol-allow-client.yaml`](netpol-allow-client.yaml). Policies are namespaced and **only enforced if the network plugin supports them** (Calico, Cilium, ...).
The script tells you if yours silently ignores them.

## Clean up

```bash
kubectl delete -f 06-services/ -f 05-deployments/deployment.yaml --ignore-not-found 2>/dev/null; kubectl delete pod client intruder --ignore-not-found
```
