# 07 · Configuration: ConfigMaps and Secrets

A database URL baked into an image means rebuilding to change it. **ConfigMaps** hold ordinary settings; **Secrets** hold sensitive values. Needs a cluster.

## ConfigMaps

```bash
./07-configmaps-secrets/configmap-demo.sh       # create, consume as env var AND file, verify inside the container
./07-configmaps-secrets/mount-trap-demo.sh      # the whole-directory mount trap
```

[`configmap.yaml`](configmap.yaml): key-value pairs, short strings or whole files; max 1 MiB; namespaced (a Pod can only use ConfigMaps from its own namespace).
[`pod-config.yaml`](pod-config.yaml) consumes it two ways: `env` copies one key into a variable (`envFrom` imports every key, skipping ones that aren't valid variable names), `volumes` + `volumeMounts` mount keys as files.

**The trap:** mounting a whole ConfigMap at a directory *replaces* that directory. Mount over `/etc/nginx` and nginx can't find its config
([`pod-mount-over-directory.yaml`](pod-mount-over-directory.yaml): crash loop, "file not found"). `subPath` mounts a single key as a single file and leaves the rest alone, at the price that
**subPath files don't receive later updates** to the ConfigMap.

## Secrets

```bash
./07-configmaps-secrets/secret-demo.sh
```

[`secret.yaml`](secret.yaml) uses `stringData` (plain text; Kubernetes encodes it) with **fake** values. If you write `data` yourself, encode with `echo -n 'value' | base64`: without `-n`, the trailing newline becomes part of the password.
[`pod-secret.yaml`](pod-secret.yaml) consumes it as an env var and a file.

### What Secrets do and don't protect

- Base64 is an encoding, not encryption: `kubectl get secret ... -o jsonpath='{.data.password}' | base64 -d`.
- By default Secrets are stored **unencrypted in etcd**. Restrict reads with RBAC (anyone who can create a Pod in a namespace can mount its Secrets), enable encryption at rest or use your cloud's key management, and consider an external secret manager.
- Env vars are easy to leak (`kubectl exec ... env`, crash dumps, logs): mounting a Secret as a file is often better.
- Never commit Secret manifests with real values: use Sealed Secrets, External Secrets Operator, or SOPS.

## Update configuration on purpose

```bash
./07-configmaps-secrets/update-config-demo.sh   # env vars don't change until the Pod restarts: kubectl rollout restart
```

Environment variables are read once at container start. Whole-directory mounts refresh eventually, but many apps read config only at startup. For automated setups, make the Pod template change whenever the config does
(config-hash annotations, Kustomize `configMapGenerator`, Helm checksum annotations: see the Argo CD course's Helm/Kustomize guide).

## Clean up

```bash
kubectl delete pod web --ignore-not-found; kubectl delete deployment config-demo --ignore-not-found
kubectl delete configmap web-config; kubectl delete secret db-credentials --ignore-not-found
```
