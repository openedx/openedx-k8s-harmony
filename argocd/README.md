# Argo CD

Argo CD Applications for the components in the Harmony Helm chart. The chart
remains a supported install. Do not install one component with both, because
the Service names differ and both create
`ClusterIssuer/harmony-letsencrypt-global`.

`application.example.yaml` files are working references for one cluster. This
repository does not apply them. Copy an example to `application.yaml` in the
git repository your Argo CD watches, then change it for that cluster. There is
no bootstrap manifest here. As the way how the Argo CD install and setup is
done highly varies company-by-company, it is left to the user to be done.

[`argocd/apps`](apps/) is the catalog chart for many clusters. It renders
`AppProject/harmony` and one Application per enabled component. Chart
repositories, names, and versions in [`argocd/apps/values.yaml`](apps/values.yaml)
match the examples. A cluster repository supplies a values file that sets
`harmony.targetRevision`, `apps.<name>.enabled`, and cluster-only settings. It
does not copy the examples. `apps.<name>.chartVersionOverride` replaces the
catalog chart version for one component. `apps.<name>.clusterValueFile` appends
a Helm values file from the cluster repository after the Harmony value file.
The cluster repository URL is added to the AppProject `sourceRepos` list.

This repository does not require a deploy key. Argo CD can read it over public
HTTPS. `argocd/applications/*/application.yaml` is gitignored in this repo so a
local copy is not committed upstream. Commit `application.yaml` in the
repository your Argo CD watches. In a fork of this repo, remove that gitignore
line before committing the copies.

## Copy an example

Each component has `argocd/applications/<app>/application.example.yaml`. Chart
values and extra manifests live next to it. Copy only the apps you want to
install.

`traefik` and `cert-manager` match the components the Helm chart enables by
default.

In the copy:

- Set `repoURL` and `targetRevision` to the git repository and revision Argo CD
  reads.
- Add that repository to `sourceRepos` of AppProject `harmony` before syncing.
  The shipped project does not list it, and Argo CD refuses sources that are not
  listed. Edit your copy of `argocd/applications/argocd/projects/harmony.yaml`,
  and point the directory source of the `argocd` Application at that copy, or
  its next sync removes the entry again.
- The examples use a source named `harmony` for value files in this repository,
  such as `$harmony/argocd/applications/traefik/values.yaml`. Keep that source
  to use these values. Add another `valueFiles` entry from your repository for
  cluster-specific settings.
- Directory sources exclude `application.yaml`, `application.example.yaml`, and
  `values.yaml`, so those files are not applied into the workload namespace.

Sync `argocd` manually before `cert-manager`, then `traefik`. Automated sync of
the `argocd` example is off (`enabled: false`, `prune: false`, `selfHeal:
true`), so creating that Application does not roll Argo CD. The manual sync
adopts Helm release `argocd` and takes ownership of AppProject `harmony`.

Set `acme.email` on the cert-manager extras chart before cert-manager requests
production certificates. The catalog chart passes `notificationEmail` through
to that chart. The ClusterIssuer is sync wave `2` so it waits for the
cert-manager CRDs. On this path the cert-manager chart installs those CRDs
(`crds.enabled: true`). The Helm chart still expects the CRDs to be applied
separately.

## Bootstrap

> [!NOTE]
> This is an example setup, no need to follow the example if you have your own
> setup.

Install release `argocd` in namespace `argocd`. A different release name or
namespace is not adopted by the `argocd` example. The values file keeps the
server on a ClusterIP, with ingress and Dex disabled. Edit
`argocd/applications/argocd/values.yaml` before the first manual sync if you
need a hostname.

```shell
# renovate: datasource=helm depName=argo-cd registryUrl=https://argoproj.github.io/argo-helm
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
helm upgrade --install argocd argo/argo-cd \
  --namespace argocd \
  --create-namespace \
  --version 10.9.2 \
  -f argocd/applications/argocd/values.yaml

kubectl apply -f argocd/applications/argocd/projects/harmony.yaml
```

Apply your root Application after the `application.yaml` files it should create
exist. Sync `argocd` in the UI before the other Applications.

## App of apps

This example creates one Application for each `application.yaml` under
`argocd/applications`. The glob does not match `application.example.yaml`.
Point `repoURL` and `targetRevision` at the repository that contains the
`application.yaml` files you committed. If those files live in another
repository, change `path` to the directory that holds them and keep each
Application's `harmony` source pointed at this repository for chart values.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: app-of-apps
  namespace: argocd
  finalizers:
    - resources-finalizer.argocd.argoproj.io
spec:
  project: default

  source:
    repoURL: https://github.com/openedx/openedx-k8s-harmony.git
    targetRevision: main
    path: argocd
    directory:
      recurse: true
      include: "applications/*/application.yaml"

  destination:
    server: https://kubernetes.default.svc
    namespace: argocd

  syncPolicy:
    automated:
      prune: true
      selfHeal: true

    syncOptions:
      - CreateNamespace=true
      - ServerSideApply=true
```

To install one component without a root app:

```shell
kubectl apply -f argocd/applications/velero/application.yaml
```

## Applications

| Application | Example | Chart | Version | Namespace |
| --- | --- | --- | --- | --- |
| `argocd` | `argocd/applications/argocd/application.example.yaml` | `argo-cd` | <!-- renovate: datasource=helm depName=argo-cd registryUrl=https://argoproj.github.io/argo-helm -->`10.9.2` | `argocd` |
| `traefik` | `argocd/applications/traefik/application.example.yaml` | `traefik` | <!-- renovate: datasource=docker depName=traefik packageName=ghcr.io/traefik/helm/traefik versioning=helm -->`41.2.0` | `traefik` |
| `cert-manager` | `argocd/applications/cert-manager/application.example.yaml` | `cert-manager` | <!-- renovate: datasource=helm depName=cert-manager registryUrl=https://charts.jetstack.io -->`v1.21.1` | `cert-manager` |
| `metrics-server` | `argocd/applications/metrics-server/application.example.yaml` | `metrics-server` | <!-- renovate: datasource=helm depName=metrics-server registryUrl=https://kubernetes-sigs.github.io/metrics-server/ -->`3.13.1` | `metrics-server` |
| `vertical-pod-autoscaler` | `argocd/applications/vertical-pod-autoscaler/application.example.yaml` | `vertical-pod-autoscaler` | <!-- renovate: datasource=helm depName=vertical-pod-autoscaler registryUrl=https://cowboysysop.github.io/charts/ -->`11.1.1` | `vertical-pod-autoscaler` |
| `elasticsearch` | `argocd/applications/elasticsearch/application.example.yaml` | `elasticsearch` | <!-- renovate: datasource=helm depName=elasticsearch registryUrl=https://helm.elastic.co -->`8.5.1` | `elasticsearch` |
| `opensearch` | `argocd/applications/opensearch/application.example.yaml` | `opensearch` | <!-- renovate: datasource=helm depName=opensearch registryUrl=https://opensearch-project.github.io/helm-charts -->`2.13.3` | `opensearch` |
| `karpenter` | `argocd/applications/karpenter/application.example.yaml` | `karpenter` | <!-- renovate: datasource=docker depName=karpenter packageName=public.ecr.aws/karpenter/karpenter versioning=helm -->`1.0.8` | `karpenter` |
| `kube-prometheus-stack` | `argocd/applications/kube-prometheus-stack/application.example.yaml` | `kube-prometheus-stack` | <!-- renovate: datasource=helm depName=kube-prometheus-stack registryUrl=https://prometheus-community.github.io/helm-charts -->`88.2.0` | `kube-prometheus-stack` |
| `headlamp` | `argocd/applications/headlamp/application.example.yaml` | `headlamp` | <!-- renovate: datasource=helm depName=headlamp registryUrl=https://kubernetes-sigs.github.io/headlamp/ -->`0.44.0` | `headlamp` |
| `velero` | `argocd/applications/velero/application.example.yaml` | `velero` | <!-- renovate: datasource=helm depName=velero registryUrl=https://vmware-tanzu.github.io/helm-charts -->`12.2.0` | `velero` |
| `vector` | `argocd/applications/vector/application.example.yaml` | `vector` | <!-- renovate: datasource=helm depName=vector registryUrl=https://helm.vector.dev -->`0.57.0` | `vector` |

`kube-prometheus-stack` is the monitoring Application. Prometheus, Grafana, and
Alertmanager stay in that one chart. Grafana is disabled in the shared values,
so set `grafana.enabled: true` in a cluster values file to install it. `vector` and `headlamp` are separate
Applications.

The load balancer Service is `traefik` in namespace `traefik`. The ingress class
stays `traefik`.

## Tutor search namespace

`K8S_HARMONY_NAMESPACE` is the namespace of the shared search Service.

- Helm install: the namespace of the `harmony` release.
- Elasticsearch Application: `elasticsearch`. The host is
  `harmony-search-cluster.elasticsearch.svc.cluster.local`.
- OpenSearch Application: `opensearch`. The host is
  `harmony-search-cluster.opensearch.svc.cluster.local`.

The Elasticsearch and OpenSearch certificate Secrets are generated on the first
sync. Later syncs ignore `data` on those Secrets, so a sync does not rotate
them. The OpenSearch Application mounts its own
`search-cluster-certificates-opensearch` Secret, unlike the Helm chart, because
the Elasticsearch Secret lives in another namespace.

## Cluster-specific values

With the catalog chart, set these in the cluster values file:

- Let's Encrypt email: `notificationEmail`.
- Echo host: `echoHost`. Empty accepts any host.
- Karpenter discovery tag: `karpenterDiscovery`. Chart settings such as
  `settings.clusterName` stay in a `clusterValueFile` over
  `argocd/applications/karpenter/values.yaml`. The Provisioner and
  AWSNodeTemplate are the same pre-1.0 APIs the Helm chart renders.
- Velero bucket, region, and endpoint: a `clusterValueFile`. Reference a
  Secret by name. Do not put access keys in git. The shared defaults remain in
  `argocd/applications/velero/values.yaml`.
- Vector sinks: `customConfig.sinks` in a `clusterValueFile`. The shared
  defaults define none, and Vector does not start without one.

With a copied example, set the same fields in the extras Helm `values` block
(`acme.email`, `host`, `discovery`) or in an extra `valueFiles` entry.
