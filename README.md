# devops-kubernetes

Manifests Kubernetes et Helm chart pour déployer la stack complète (Spring Boot + Angular MFE) sur un cluster K8s.

> **Objectif :** illustrer un déploiement production-grade avec rolling updates, HPA, Ingress TLS, gestion des secrets et déploiement piloté par Helm.

---

## Structure

```
devops-kubernetes/
├── manifests/
│   ├── backend/
│   │   ├── namespace.yml          # Namespace devops-app
│   │   ├── configmap.yml          # Variables d'environnement
│   │   ├── deployment.yml         # Deployment Spring Boot (2 réplicas)
│   │   ├── service.yml            # Service ClusterIP
│   │   └── hpa.yml                # HorizontalPodAutoscaler
│   ├── frontend/
│   │   ├── deployment.yml         # Shell + Remote Angular
│   │   └── service.yml            # Services ClusterIP
│   └── ingress/
│       └── ingress.yml            # Ingress nginx + TLS (cert-manager)
├── helm/
│   └── devops-app/                # Helm chart unifié
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
├── scripts/
│   └── setup-cluster.sh           # Bootstrap cluster (ingress, cert-manager, secrets)
└── .github/workflows/
    └── deploy.yml                 # Déploiement déclenché manuellement
```

---

## Architecture sur le cluster

```
Internet
   │ :443
   ▼
Ingress (nginx + cert-manager TLS)
   ├── app.djihadi.dev     → angular-shell   (Deployment, 2 pods)
   ├── api.djihadi.dev     → spring-api      (Deployment, 2-6 pods via HPA)
   └── remote.djihadi.dev  → angular-remote  (Deployment, 1 pod)
```

---

## Prérequis

- kubectl configuré sur le cluster cible
- Helm 3.14+
- ingress-nginx et cert-manager installés (script fourni)

---

## Démarrage rapide / Quick start

### 1. Bootstrap du cluster (une seule fois)

```bash
export GHCR_USER=A-Djihadi
export GHCR_TOKEN=ghp_xxxx
bash scripts/setup-cluster.sh
```

### 2. Déployer avec Helm

```bash
helm upgrade --install devops-app ./helm/devops-app \
  --namespace devops-app \
  --create-namespace \
  --set image.api.tag=1.0.0
```

### 3. Déployer les manifests bruts (kubectl)

```bash
kubectl apply -f manifests/backend/
kubectl apply -f manifests/frontend/
kubectl apply -f manifests/ingress/
```

---

## Bonnes pratiques illustrées

| Pattern | Implémentation |
|---|---|
| Rolling update sans downtime | `maxUnavailable: 0`, `maxSurge: 1` |
| Autoscaling | HPA sur CPU/mémoire |
| Sécurité container | `runAsNonRoot`, `readOnlyRootFilesystem` |
| Gestion des secrets | `imagePullSecrets` + Vault-ready |
| TLS automatique | cert-manager + Let's Encrypt |
| Liveness / Readiness | Endpoints Spring Boot Actuator |

---

## Variables Helm personnalisables

```bash
# Changer le nombre de réplicas
helm upgrade devops-app ./helm/devops-app --set replicaCount.api=3

# Déployer un tag spécifique
helm upgrade devops-app ./helm/devops-app --set image.api.tag=1.2.0
```

---

*Auteur : [Djihadi Ahamdy](https://djihadi.dev)*
