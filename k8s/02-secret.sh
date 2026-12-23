#!/usr/bin/env bash
set -euo pipefail
: "${NS:?Sourcez scripts/params.sh d'abord}"
: "${DB_NAME:?Sourcez scripts/params.sh d'abord}"
read -r -s -p "Mot de passe PostgreSQL : " PGPASS
echo
kubectl create secret generic db-secret \
  --namespace "$NS" \
  --from-literal=POSTGRES_USER=isi \
  --from-literal=POSTGRES_PASSWORD="$PGPASS" \
  --from-literal=POSTGRES_DB="$DB_NAME" \
  --dry-run=client -o yaml | kubectl apply -f -
unset PGPASS
