# ☸️ OracleSecLab — Kubernetes Deployment

## Why Kubernetes? (Read this first)

**Kubernetes is NOT here to make the lab lighter.** On a single machine, Docker
Compose is simpler and uses fewer resources — use that for personal practice.

K8s earns its place in exactly one scenario: **running many isolated copies of
the lab at once on shared infrastructure** — i.e. a classroom or CTF event where
every student or team needs their *own* vulnerable instance. It gives you:

| Benefit | Why it matters for this lab |
|:---|:---|
| **Tenant isolation** | Each team runs in its own namespace. When Team A poisons `update_url` (Challenge 3) or inflates credits (Challenge 2), it **cannot** affect Team B's database or flags. See [Keep the teams apart](#keep-the-teams-apart) for what the cluster has to support. |
| **Mass provisioning / teardown** | Spin up 30 independent instances with a `for` loop, and delete them all after the exam with one command. |
| **Self-healing** | If a web or Oracle pod crashes, K8s restarts it automatically — no instructor babysitting during a timed competition. |
| **Resource governance** | Per-namespace `ResourceQuota` caps CPU/RAM so one noisy team can't starve the rest. |
| **Multi-node scheduling** | Many Oracle instances (~2 GB RAM each) won't fit on one host; K8s spreads them across a node pool. |

If you just want to *play the lab yourself*, use
[Docker Compose](../docs/DOCKER_GUIDE.md) instead and skip this directory.

> ⚠️ Deliberately vulnerable app — deploy only on a private/isolated cluster,
> never on an internet-facing one.

**Nothing about the challenges changes.** These manifests run the *same* web
image built from `docker/Dockerfile`, with the same env-var wiring, the same
in-pod partner server on `:8081`, and the same `schema.sql`/`seed.sql`/`vault.sql`.

---

## Files

| File | Purpose |
|:---|:---|
| `configmap.yaml` | Non-secret DB connection settings (`DB_HOST=oracle`, service `FREEPDB1`, …) |
| `secret.yaml` | Lab credentials (well-known defaults, not real secrets) |
| `oracle-statefulset.yaml` | Oracle 23c Free + 10 Gi PersistentVolume + health probes |
| `oracle-service.yaml` | Headless Service `oracle` (stable in-cluster DNS) |
| `web-deployment.yaml` | PHP/Apache portal (same image as Docker), partner server in-pod |
| `web-service.yaml` | ClusterIP for the portal (port 80) and the partner manifest (port 8081) |
| `networkpolicy.yaml` | Lets only the web pod of the same namespace connect to Oracle |
| `ingress.yaml` | *Optional* per-team hostnames (needs an ingress controller) |
| `kustomization.yaml` | Base bundle for one instance |

---

## Prerequisites

- A Kubernetes cluster: `minikube`, `kind`, `k3s`, or a real cluster with a
  default `StorageClass` (for the Oracle PVC) and **amd64** nodes.
- `kubectl` (and `kustomize`, built into modern `kubectl`).
- Outbound access to `ghcr.io` from the nodes (to pull the web image).

### The web image

CI publishes the web image to GHCR on every push to `master`:

```
ghcr.io/khanh1916/oracle-sec-lab-web:latest
```

`web-deployment.yaml` already points at it, so the cluster pulls it directly —
**no build step needed**. Pin a specific build with an immutable tag instead of
`latest` (e.g. `:1.2.3` or a `:sha-<short>` tag from the package page) when you want
every team on the exact same image.

**Optional — use a local build** (e.g. after editing PHP source, or offline).
Tag it with the same name so no manifest change is needed:

```bash
# from the repository root
docker build -t ghcr.io/khanh1916/oracle-sec-lab-web:latest -f docker/Dockerfile .

# minikube
minikube image load ghcr.io/khanh1916/oracle-sec-lab-web:latest
# kind
kind load docker-image ghcr.io/khanh1916/oracle-sec-lab-web:latest
```

`imagePullPolicy: IfNotPresent` makes the cluster use the loaded image instead
of pulling.

---

## Single instance (quick try)

```bash
kubectl create namespace oracle-sec-lab
kubectl apply -k k8s/ -n oracle-sec-lab

# watch it come up (Oracle first boot takes several minutes)
kubectl get pods -n oracle-sec-lab -w
```

Once the `web` pod is Ready, forward the portal and the partner manifest
(Challenge 3) to your machine:

```bash
kubectl port-forward -n oracle-sec-lab svc/web 8080:80 8081:8081
```

Open **http://localhost:8080/dbs401-oracle-app** and log in
(`student1` / `Student@123`, or `admin` / `Admin@DBS401!2024`).

Tear down:

```bash
kubectl delete namespace oracle-sec-lab
```

---

## Multi-team CTF (the real reason for K8s)

Give each team an isolated namespace from the same base bundle:

```bash
# Provision teams 01..10
for i in $(seq -w 1 10); do
  ns="team$i"
  kubectl create namespace "$ns"
  kubectl apply -k k8s/ -n "$ns"
done
```

Each namespace gets its own Oracle DB and its own partner server. Expose them
however suits your setup:

- **Ingress (recommended):** apply `ingress.yaml` per namespace with distinct
  hosts (e.g. `team01.oraclelab.local` and `partner.team01.oraclelab.local`),
  pointing DNS or `/etc/hosts` at the ingress controller.
- **Quick demo:** `kubectl port-forward -n team01 svc/web 8110:80 8111:8081`,
  `... -n team02 svc/web 8120:80 8121:8081`, and so on.

### Keep the teams apart

All instances share the same well-known database passwords, so a namespace alone
does not stop a pod of one team from logging in to the Oracle of another team.
`networkpolicy.yaml` does: Oracle accepts connections only from the web pod of its
own namespace. The cluster needs a network plugin that enforces NetworkPolicy, for
example Calico or Cilium. Others accept the file and ignore it. To check, try to
connect from another namespace. This has to fail:

```bash
kubectl run probe -n team02 --rm -it --restart=Never --image=alpine -- \
  nc -zv -w 5 oracle.team01.svc.cluster.local 1521
```

### Unique flags per team

By default every instance uses the same committed flag values. For a real
competition, give each team its own randomly generated flags by setting
`RANDOMIZE_FLAGS=1` on the web container. Add it to `web-deployment.yaml` (or an
overlay) under the container's env:

```yaml
env:
  - name: RANDOMIZE_FLAGS
    value: "1"
```

Flags are generated once, on first boot, and persist in that namespace's
database — stable for the whole event, and distinct from every other team's, so
a flag captured in one namespace is worthless in another. The challenge
mechanics are identical; only the values differ. (The static flags in
`docs/ANSWER_KEY.md` and `tools/` apply only when randomization is off.)

To look up the flags of one team:

```bash
echo "SELECT config_key, config_value FROM DBS401_RUNTIME.RUNTIME_FLAGS;" \
  | kubectl exec -i -n team01 oracle-0 -- sqlplus -s system/oracle@//localhost/FREEPDB1
```

Add a safety cap per team (optional):

```bash
kubectl create quota lab-quota -n team01 \
  --hard=requests.cpu=1,requests.memory=3Gi,limits.memory=4Gi
```

Tear everything down after the event:

```bash
for i in $(seq -w 1 10); do kubectl delete namespace "team$i"; done
```

---

## Challenge 3 (Supply Chain) under Kubernetes

The baseline flow is unchanged: `admin.php` reads `update_url` from
`CONFIG_STORE` (default `http://127.0.0.1:8081/manifest.json`, served inside the
web pod). To exploit, poison `update_url` via `partner_config.php` to point at a
rogue manifest advertising a higher version.

The rogue manifest needs the `flag_part` of the baseline manifest. Players read it
at `http://localhost:8081/manifest.json` (port-forward) or
`http://partner.oraclelab.local/manifest.json` (Ingress). With random flags it is
different for every team.

Host your rogue manifest somewhere the **web pod** can reach. Options:
- Run it as another pod/Service in the same namespace and set the URL to that
  Service's DNS name, e.g. `http://rogue.team01.svc.cluster.local/manifest.json`.
- Use any HTTP endpoint reachable from the pod network.

The version comparison and the server-side suffix work as in the Docker/VM setup.

---

## Troubleshooting

| Symptom | Fix |
|:---|:---|
| `oracle` pod stuck `0/1` for minutes | Normal on first boot — DB creation is slow; the startupProbe allows ~10 min. |
| `web` pod `ImagePullBackOff` | Nodes can't reach `ghcr.io`, or the GHCR package isn't public yet. Check `kubectl describe pod`; as a fallback, load a local build (see "The web image"). |
| PVC `Pending` | Your cluster has no default `StorageClass`; install one (minikube/kind ship one by default). |
| Portal answers, but every link of the Ingress leads to the same page | A `rewrite-target` annotation is set on the Ingress. The portal needs its paths unchanged, so remove it. |
| Portal: "Database connection failed" | The `oracle` pod isn't Ready yet; the web pod retries automatically — wait and refresh. |
