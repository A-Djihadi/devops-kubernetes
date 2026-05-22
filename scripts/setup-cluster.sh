#!/usr/bin/env bash
# Script de bootstrap d'un cluster Kubernetes (kind / k3s / AKS / GKE)
# Installe : ingress-nginx, cert-manager, crée le namespace et le secret GHCR

set -euo pipefail

NAMESPACE="devops-app"
GHCR_USER="${GHCR_USER:?Définir GHCR_USER}"
GHCR_TOKEN="${GHCR_TOKEN:?Définir GHCR_TOKEN}"

echo "Installation de ingress-nginx..."
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update
helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace

echo "Installation de cert-manager..."
helm repo add jetstack https://charts.jetstack.io
helm upgrade --install cert-manager jetstack/cert-manager \
  --namespace cert-manager --create-namespace \
  --set installCRDs=true

echo "Création du namespace $NAMESPACE..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -

echo "Création du secret GHCR..."
kubectl create secret docker-registry ghcr-secret \
  --namespace "$NAMESPACE" \
  --docker-server=ghcr.io \
  --docker-username="$GHCR_USER" \
  --docker-password="$GHCR_TOKEN" \
  --dry-run=client -o yaml | kubectl apply -f -

echo "Cluster prêt."
