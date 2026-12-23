#!/usr/bin/env bash
# Usage : ./scripts/empreinte.sh <numéro : 1 au début, 2 après la reconstruction>
# Calcule l'empreinte de votre cluster et l'enregistre dans preuves/ et sur votre namespace.
set -euo pipefail
: "${MATRICULE:?Sourcez d’abord scripts/params.sh}"
S="${1:-1}"
kubectl get ns "$NS" >/dev/null 2>&1 || { echo "Créez d’abord votre namespace (k8s/00-namespace.yaml)"; exit 1; }
UID_NS=$(kubectl get ns "$NS" -o jsonpath='{.metadata.uid}')
NOEUDS=$(kubectl get nodes -o jsonpath='{range .items[*]}{.metadata.name}={.status.addresses[0].address} uid={.metadata.uid} créé={.metadata.creationTimestamp} {end}')
VERSION=$(kubectl get nodes -o jsonpath='{.items[0].status.nodeInfo.kubeletVersion}')
if command -v sha256sum >/dev/null; then H="sha256sum"; else H="shasum -a 256"; fi
CODE=$(printf '%s|%s|%s' "$MATRICULE" "$UID_NS" "$NOEUDS" | $H | cut -c1-12)
kubectl annotate ns "$NS" "isi.sn/empreinte-s${S}=${CODE}" --overwrite >/dev/null
mkdir -p preuves
{
  echo "matricule  : $MATRICULE"
  echo "empreinte  : n° $S"
  echo "date (UTC) : $(date -u '+%Y-%m-%d %H:%M:%S')"
  echo "machine    : $(hostname) — $(uname -sr)"
  echo "contexte   : $(kubectl config current-context)"
  echo "namespace  : $NS (uid $UID_NS)"
  echo "nœuds      : $NOEUDS"
  echo "kubelet    : $VERSION"
  echo "EMPREINTE  : $CODE"
} | tee "preuves/empreinte-s${S}.txt"
