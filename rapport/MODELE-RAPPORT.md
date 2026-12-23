# Modèle de rapport — à exporter en PDF : rapport/rapport-<matricule>.pdf

**Page de garde** : nom, matricule, URL du dépôt, cluster utilisé (Rancher Desktop ou Docker Desktop), empreintes n° 1 et n° 2, date.

**Règles pour chaque capture**
- Écran complet : terminal et horloge du système visibles, sans recadrage.
- L'invite personnalisée `[HH:MM:SS <matricule>@<machine> …]` doit apparaître au-dessus de la sortie.
- Sous chaque capture : son numéro (Cxx), une légende d'une ligne, puis vos réponses aux questions Qx.y.

| N° | Exercice | Ce que la capture doit montrer |
|---|---|---|
| C01 | 0 | `params.sh`, `kubectl get nodes -o wide` et l'empreinte n° 1 |
| C02 | 1 | `kubectl describe resourcequota,limitrange` |
| C03 | 1 | Secret `db-secret` en YAML puis décodé avec `base64 -d` |
| C04 | 2 | `kubectl get deploy,pods -o wide -l app=api` |
| C05 | 2 | Pods pendant la mise à jour défaillante + `rollout status` |
| C06 | 2 | `kubectl rollout history deploy/api` après le retour arrière |
| C07 | 2 | `kubectl get hpa` (cible chiffrée) et `kubectl top pods` |
| C08 | 3 | Page du front dans le navigateur (port visible dans l'URL) |
| C09 | 3 | Boucle `curl …/api/hostname` et `kubectl get pods -l app=api` |
| C10 | 3 | EndpointSlices du Service `api` et `nslookup` |
| C11 | 3 | Page modifiée : avant et après `rollout restart` |
| C12 | Reconstruction | `kubectl get all` après suppression du namespace et `kubectl apply -f k8s/` + empreinte n° 2 |
| C13 | 4 | `kubectl get sts,pvc,pv` et `kubectl get pods -o wide` |
| C14 | 4 | Adminer connecté, table `notes` visible |
| C15 | 4 | Données relues après suppression de `postgres-0` (IP avant et après) |
| C16 | 5 | Symptôme : `get pods`, `describe` (Events) et/ou `logs` |
| C17 | 5 | `worker` en 1/1 READY après correction, avec ses logs |
| C18 | 6 | `kubectl auth can-i` : 3 tests (2 refus, 1 accord minimum) |
| C19 | 6 | Accès à `api` bloqué depuis un Pod de test, autorisé depuis `front` |
| C20 | 7 | `kubectl get pods,pdb` avant, pendant et après la maintenance (drain + uncordon) |
| C21 | 7 | Résumé de `charge.log` : `awk '{print $NF}' preuves/charge.log \| sort \| uniq -c` |
