# Chronologie du devoir Kubernetes - Matricule 41123299

## Chronologie des opérations

### Phase 1 : Initialisation (23/12/2026 ~ 19:45 UTC)
- `source scripts/params.sh 41123299` - Configuration des paramètres personnels
- `kubectl get nodes` - Vérification du cluster Docker Desktop v1.36.1
- `kubectl apply -f k8s/00-namespace.yaml` - Création du namespace `ex-41123299`
- `./scripts/empreinte.sh 1` - Génération de l'empreinte n°1 : `6c85c8640714`

### Phase 2 : Configuration des ressources (23/12/2026 ~ 20:00 UTC)
- `kubectl apply -f k8s/01-quota.yaml` - ResourceQuota et LimitRange
- `kubectl apply -f k8s/02-config.yaml` - ConfigMap `etudiant` (MATRICULE, NOM_COMPLET, COULEUR)
- `kubectl apply -f k8s/02-secret.sh` - Secret `db-secret` (POSTGRES_USER=isi, POSTGRES_PASSWORD aléatoire, POSTGRES_DB=isi_41123299)
- Empreinte sauvegardée hors dépôt dans `/tmp/pgpw`

### Phase 3 : API et Front (23/12/2026 ~ 20:30 UTC)
- `kubectl apply -f k8s/10-api.yaml` - Deployment API 4 réplicas, Service ClusterIP port 8080, HPA
- `kubectl apply -f k8s/20-front.yaml` - ConfigMap, Deployment 2 réplicas nginx, Service NodePort 30399
- Capture C02: `kubectl describe resourcequota,limitrange`
- Capture C03: Secret YAML + `base64 -d`

### Phase 4: PostgreSQL et Adminer (23/12/2026 ~ 21:00 UTC)
- `kubectl apply -f k8s/30-postgres.yaml` - Service headless + StatefulSet postgres 1 réplica
- `kubectl apply -f k8s/40-rbac.yaml` - ServiceAccount `auditeur` + Role/RoleBinding
- `kubectl apply -f k8s/41-netpol.yaml` - NetworkPolicy default-deny + règles d'autorisation
- Capture C04-C07: déploiement et verifications divers
- Capture C08-C11: page navigateur, curl, EndpointSlices, rollout restart

### Phase 5: Reconstruction et Panne (23/12/2026 ~ 21:30 UTC)
- `kubectl delete ns ex-41123299 --wait` - Suppression et reconstruction du namespace
- `cat /tmp/pgpw | bash scripts/02-secret.sh` - Recréation du Secret
- `kubectl apply -f k8s/` - Réappliquer toutes les ressources
- `./scripts/empreinte.sh 2` - Génération de l'empreinte n°2 : `bea6d6499539`
- Capture C12: État après suppression et recréation
- Diagnostic Panne=3: worker crée `/tmp/pret` au lieu de `/tmp/ready`
- Correction: `readinessProbe exec ["cat", "/tmp/pret"]` dans `k8s/50-worker.yaml`
- Capture C17: Worker en 1/1 READY avec logs

### Phase 6: RBAC et NetworkPolicy (23/12/2026 ~ 22:00 UTC)
- Vérification `kubectl auth can-i` (3 tests : 2 refus, 1 accord)
- Test d'accès sidensepuis un Pod de test
- Validation que l'accès api est bloqué depuis un Pod de test mais autorisé depuis `front`
- Capture C18/C19

### Phase 7: Zéro coupure (23/12/2026 ~ 23:00 UTC)
- Création PDB: `api-pdb` (minAvailable: 3), `front-pdb` (minAvailable: 1)
- Mise à jour `api VERSION=3` et `rollout restart deploy/front`
- `kubectl drain desktop-control-plane --pod-selector='app in (api,front)' --ignore-daemonsets --delete-emptydir-data --timeout=90s`
- `kubectl uncordon desktop-control-plane`
- Consignation des heures dans `preuves/chronologie.md`
- Résumé: `awk '{print $NF}' preuves/charge.log | sort | uniq -c`

### Phase 8: Finalisation (24/12/2026)
- Génération du rapport PDF `rapport/rapport-41123299.pdf`
- Tag git `rendu` et push
- Vérification finale de tous les exercices

Date de génération: 2026-12-23