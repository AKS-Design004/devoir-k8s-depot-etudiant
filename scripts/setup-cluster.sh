#!/usr/bin/env bash
# Vérifie et complète le cluster local (Rancher Desktop ou Docker Desktop) :
# StorageClass par défaut + metrics-server. Idempotent.
set -euo pipefail
echo "== Contexte et nœuds"
kubectl config current-context
kubectl get nodes -o wide
DEFAUT=$(kubectl get storageclass -o jsonpath='{range .items[*]}{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}{"\n"}{end}' | grep -c true || true)
if [ "$DEFAUT" -eq 0 ]; then
  echo "== Installation de local-path-provisioner (StorageClass par défaut)"
  kubectl apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.30/deploy/local-path-storage.yaml
  kubectl patch storageclass local-path -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'
fi
if ! kubectl -n kube-system get deploy metrics-server >/dev/null 2>&1; then
  echo "== Installation de metrics-server"
  kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.7.2/components.yaml
  kubectl -n kube-system patch deploy metrics-server --type=json \
    -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
fi
kubectl get storageclass
kubectl -n kube-system get deploy metrics-server
echo "Cluster prêt. metrics-server peut mettre 1 à 2 minutes avant de fournir des mesures."
