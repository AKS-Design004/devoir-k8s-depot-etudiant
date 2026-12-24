# Chronologie réelle du devoir Kubernetes - Matricule 41123299

Session exécutée le 24/12/2026 (heures UTC) dans WSL Ubuntu-24.04 sur le cluster Docker Desktop v1.36.1 (contexte `docker-desktop`, nœud `desktop-control-plane`).
Toutes les commandes et sorties sont dans `preuves/session.log` (journal `script`).

## Exercice 0 - Démarrage (00:06)
- 00:06:23 `source scripts/params.sh 41123299` : NS=ex-41123299, API_REPLICAS=4, API_MEM_LIMIT=160Mi, NODEPORT_FRONT=30399, NODEPORT_ADMINER=31399, DB_NAME=isi_41123299, COULEUR=slateblue, PANNE=3.
- 00:06:33 `kubectl get nodes -o wide` : desktop-control-plane Ready, v1.36.1, 172.23.0.3.
- 00:06:56 `kubectl apply -f k8s/00-namespace.yaml` puis `./scripts/empreinte.sh 1` : EMPREINTE 1 = `9a582366862b` (uid namespace `4920d7e2-ed26-4bee-9658-fd48ac6076b6`).

## Exercice 1 - Isolation et configuration (00:07)
- 00:07:08 `kubectl apply -f k8s/01-quota.yaml`, `k8s/02-config.yaml` ; `bash k8s/02-secret.sh < /tmp/pgpw` : Secret `db-secret` créé (mot de passe aléatoire stocké hors dépôt dans `/tmp/pgpw`).
- 00:07:10 `kubectl describe resourcequota,limitrange` ; `kubectl get secret db-secret -o yaml` ; décodage base64 : `isi`, `isi_41123299`, mot de passe 48 octets.

## Exercice 2 - API : Deployment, sondes, mises à jour, HPA (00:07 - 00:10)
- 00:07:24 `kubectl apply -f k8s/10-api.yaml` et `20-front.yaml` : api 4/4, front 2/2.
- Mise à jour réussie : `kubectl set env deploy/api VERSION=2`, annotation change-cause, rollout réussi.
- Mise à jour défaillante : `kubectl set image deploy/api api=.../agnhost:2.40-isi` ; pod `api-6d8f99cd76-c7ns7` 0/1 ErrImagePull ; 4 anciens pods api 1/1 Running ; `kubectl rollout status --timeout=60s` : `error: timed out waiting for the condition`.
- 00:10:16 `kubectl rollout undo deploy/api` : retour arrière réussi ; `kubectl rollout history deploy/api` : révisions 1 (v1), 3 (v2), 4 (v2).
- QoS des pods api : `Burstable`. HPA : cpu 2%/60%, min 4 max 6, 4 réplicas ; `kubectl top pods` OK.

## Exercice 3 - Front, Services et DNS (00:11 - 00:12)
- 00:11 Configuration `index.html` : Version 2 appliquée au ConfigMap `front-site` ; la page reste Version 1 (montage subPath) ; après `kubectl rollout restart deploy/front` : page Version 2 servie par `front-9ccd67fc8-qb2pn`.
- 00:12 Boucle curl `/api/hostname` (8 appels) : `api-7d4bb59d9d-hmhlk`, `2s5xz`, `nk6gv`, `rp9vt` (les 4 pods api).
- EndpointSlices `api-2q5pc` : 10.244.0.30, .31, .32 + 1 ; nslookup `api.ex-41123299.svc.cluster.local` = `10.96.169.63`.

## Reconstruction (00:14)
- 00:14 `kubectl delete ns ex-41123299 --wait` puis `kubectl apply -f k8s/00-namespace.yaml`, `bash k8s/02-secret.sh`, `kubectl apply -f k8s/` : toutes les ressources recréées.
- 00:14:28 `./scripts/empreinte.sh 2` : EMPREINTE 2 = `fcef9c8ce6f1` (uid namespace `c72a782c-5362-4fb5-bd67-e85d3192adc5`).

## Exercice 4 - PostgreSQL : StatefulSet et persistance (00:15)
- 00:15:24 Table `notes` créée, ligne `Abdou Karime THIAM` insérée (id 1, cree 2026-12-24 00:15:24.284529+00).
- 00:15:44 IP avant : `10.244.0.47` ; `kubectl delete pod postgres-0` ; recréation : IP `10.244.0.48`, même nœud ; `SELECT * FROM notes` : la ligne est toujours présente.
- PVC `data-postgres-0` Bound vers le PV `pvc-463a02f6-b47d-45bb-bb1f-d3de45e73911` (1Gi, standard).
- Adminer HTTP 200 sur 127.0.0.1:31399 ; connexion pgsql/postgres/isi/isi_41123299 : table `notes` visible.

## Exercice 5 - Diagnostic worker (00:16)
- 00:16:11 `./scripts/panne.sh` (PANNE=3) : pod `worker-f4d5f478d-hq6pv` 0/1 Running, RESTARTS 0 ; événement `Warning Unhealthy ... Readiness probe failed: cat: can't open '/tmp/ready': No such file or directory`.
- 00:16:38 Correction : `readinessProbe.exec.command = ["cat","/tmp/pret"]` dans `k8s/50-worker.yaml`, appliqué : worker 1/1 READY, logs `traitement HH:MM:SS`.

## Exercice 6 - RBAC et NetworkPolicy (00:17)
- 00:17:xx `kubectl auth can-i` avec `system:serviceaccount:ex-41123299:auditeur` : list pods = yes, delete pods = no, get secrets = no.
- Pod de test vers `http://api:8080/hostname` : `wget: download timed out` (bloqué) ; depuis le pod front : réponse `api-7dcb4fb5f5-xc684` (autorisé) ; `/sante` répond 200.

## Exercice 7 - Maintenance sans coupure (00:22 - 00:25)
- 00:22:21 Démarrage du générateur de charge (boucle curl toutes les 200 ms vers http://127.0.0.1:30399/api/hostname) -> `preuves/charge.log`.
- 00:22:35 `kubectl set env deploy/api VERSION=3` + annotation change-cause, rollout réussi.
- 00:23:02 `kubectl rollout restart deploy/front`, rollout réussi.
- 00:23:16 État avant maintenance : api 4/4, front 2/2, PDB api-pdb minAvailable 3 (allowed 1), front-pdb minAvailable 1 (allowed 1).
- 00:23:17 `kubectl drain desktop-control-plane --pod-selector='app in (api,front)' --ignore-daemonsets --delete-emptydir-data --timeout=90s` : nœud cordonné ; 1 pod api et 1 pod front évincés puis remplacés en Pending (nœud SchedulingDisabled) ; PDB allowed disruptions = 0 ; évictions suivantes refusées (`Cannot evict pod as it would violate the pod's disruption budget`).
- 00:24:49 Le drain s'arrête avec code 1 après le délai global de 1m30s (`global timeout reached: 1m30s`) ; pods restants : 3 api Running + 1 Pending, 1 front Running + 1 Pending.
- 00:24:50 `kubectl uncordon desktop-control-plane` ; 00:25:02 pods api/front tous Running (4/4 et 2/2).
- 00:25:24 Fin du générateur : 381 requêtes, `awk '{print $NF}' preuves/charge.log | sort | uniq -c` -> `381 200` (0 échec).
- 00:25:38 Fin du journal `script` (`preuves/session.log`).

## Remarque sur l'accès aux NodePorts
Docker Desktop sur ce poste n'a pas publié les NodePorts 30399/31399 sur 127.0.0.1. Les tests HTTP locaux ont donc utilisé un relais local sur 127.0.0.1:30399 et 127.0.0.1:31399 vers les Services Kubernetes `front` et `adminer` (via `kubectl proxy`), sans modifier les manifestes. Les Services restent de type NodePort avec les ports 30399 et 31399.
