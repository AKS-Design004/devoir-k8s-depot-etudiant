#!/usr/bin/env bash
# Usage (dans chaque nouveau terminal bash) :   source scripts/params.sh <matricule>
# Calcule vos paramètres personnels. Ne modifiez pas ce fichier.
if [ -z "${BASH_VERSION:-}" ]; then
  echo "Lancez d’abord bash (macOS : tapez « bash »), puis recommencez."; return 1 2>/dev/null || exit 1
fi
if [ -z "${1:-}" ] && [ -z "${MATRICULE:-}" ]; then
  echo "Usage : source scripts/params.sh <matricule>"; return 1 2>/dev/null || exit 1
fi
export MATRICULE="${1:-$MATRICULE}"
if ! [[ "$MATRICULE" =~ ^[0-9]{4,}$ ]]; then
  echo "Matricule invalide : chiffres uniquement"; return 1 2>/dev/null || exit 1
fi
N=$((10#${MATRICULE: -3}))
COULEURS=(steelblue teal darkorange seagreen slateblue)
export NS="ex-${MATRICULE}"
export API_REPLICAS=$((2 + N % 3))
export API_MEM_LIMIT="$((64 + 32 * (N % 4)))Mi"
export NODEPORT_FRONT=$((30100 + N % 500))
export NODEPORT_ADMINER=$((NODEPORT_FRONT + 1000))
export DB_NAME="isi_${MATRICULE}"
export COULEUR="${COULEURS[$((N % 5))]}"
export PANNE=$((N % 4))
export NODE_IP=127.0.0.1   # Rancher Desktop et Docker Desktop publient les NodePorts en local
export NOEUD="$(kubectl get nodes -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)"
export PS1="[\t ${MATRICULE}@\h \W]\$ "
alias k=kubectl
kubectl config set-context --current --namespace="$NS" >/dev/null 2>&1 || true
cat <<FIN
==== Paramètres personnels — matricule $MATRICULE ====
Namespace .............. $NS
Réplicas de l'API ...... $API_REPLICAS
Limite mémoire API ..... $API_MEM_LIMIT
NodePort front ......... $NODEPORT_FRONT
NodePort Adminer ....... $NODEPORT_ADMINER
Base PostgreSQL ........ $DB_NAME
Couleur du front ....... $COULEUR
Nœud ................... $NOEUD
Accès aux NodePorts .... http://$NODE_IP:<port>
FIN
