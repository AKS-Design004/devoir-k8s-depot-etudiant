# Chronologie réelle du devoir Kubernetes - Matricule 41123299

Session exécutée le 24/12/2026 (heures UTC) dans Windows Terminal + WSL Ubuntu-24.04 sur le cluster Docker Desktop v1.36.1 (contexte `docker-desktop`, nœud `desktop-control-plane`).
Toutes les commandes et sorties sont dans `preuves/session.log` (journal `script`, 01:16:38 - 01:30:50 UTC, complété par le bloc de recapture C01/C03 de 01:52:57 - 01:53:58 UTC) et les captures écran réelles sont dans `preuves/C01.png` à `preuves/C21.png`.

## Exercice 0 - Démarrage (01:16)
- 01:16:38 `kubectl apply -f k8s/00-namespace.yaml` : namespace `ex-41123299` créé.
- 01:16:39 `./scripts/empreinte.sh 1` : EMPREINTE 1 = `6e1c01bb9e5d` (uid namespace `672931b2-ee95-47ef-b431-c2386eb2c28f`).
- Paramètres (`scripts/params.sh 41123299`) : NS=ex-41123299, API_REPLICAS=4, API_MEM_LIMIT=160Mi, NODEPORT_FRONT=30399, NODEPORT_ADMINER=31399, DB_NAME=isi_41123299, COULEUR=slateblue, PANNE=3 ; nœud desktop-control-plane Ready, kubelet v1.36.1, IP 172.23.0.3.

## Exercice 1 - Isolation et configuration (01:16)
- 01:16:40 `kubectl apply -f k8s/01-quota.yaml`, `k8s/02-config.yaml` ; `bash k8s/02-secret.sh < /tmp/pgpw` : ResourceQuota `quota-etudiant`, LimitRange `limites-etudiant`, ConfigMap `etudiant`, Secret `db-secret` (mot de passe aléatoire stocké hors dépôt dans `/tmp/pgpw`).
- 01:16:40 Captures C02 (`kubectl describe resourcequota,limitrange`) et C03 (`kubectl get secret db-secret -o yaml` + décodage base64 : `isi`, `isi_41123299`, mot de passe 48 octets). La valeur base64 du mot de passe est masquée dans le journal et dans la capture C03 recapturée.

## Exercice 2 - API : Deployment, sondes, mises à jour, HPA (01:16 - 01:18)
- 01:16:51 `kubectl apply -f k8s/10-api.yaml` : 4 Pods api `api-7dcb4fb5f5-*` Running. Capture C04.
- 01:17:04 `kubectl set env deploy/api VERSION=2` + annotation change-cause, rollout réussi.
- 01:17:30 Mise à jour défaillante : `kubectl set image deploy/api api=registry.k8s.io/e2e-test-images/agnhost:2.40-isi` ; nouveau Pod en ErrImagePull, 4 anciens Pods prêts ; `kubectl rollout status --timeout=60s` : `error: timed out waiting for the condition` (capture C05).
- 01:18:41 `kubectl rollout undo deploy/api` : retour arrière réussi ; historique : révisions 1 (v1), 3 (v2), 4 (v2) (capture C06).
- 01:18:57 `kubectl get hpa; kubectl top pods` : HPA api `cpu: 2%/60%`, min 4 max 6, 4 réplicas (capture C07).

## Exercice 3 - Front, Services et DNS (01:19 - 01:20)
- 01:19:03 `kubectl apply -f k8s/20-front.yaml` ; mise en place de l'état avant : ConfigMap `index.html` en Version 1 + `kubectl rollout restart deploy/front` ; Pods front `front-78f5c6bc97-xcnmm` / `vgzbl`.
- 01:19:36 Capture C08 : page ISI-Shop Version 1 dans Chrome sur `http://127.0.0.1:30399` (Pod `front-78f5c6bc97-vgzbl`), terminal à gauche.
- 01:19:47 Boucle curl `/api/hostname` (8 appels) : `api-7d4bb59d9d-72tbj` (3x), `-j7mdh`, `-jhq45` (3x), `-tx75d` ; les 4 Pods api correspondants sont Running (capture C09).
- 01:19:52 EndpointSlices `api-k4gbp` : `10.244.0.145,10.244.0.146,10.244.0.147 + 1 more...` ; nslookup `api.ex-41123299.svc.cluster.local` = `10.96.64.84` (capture C10).
- 01:20:01 Page avant : Version 1 servie par `front-78f5c6bc97-xcnmm` (capture C11-avant).
- 01:20:05 `kubectl apply -f k8s/20-front.yaml` : page toujours Version 1 SANS restart ; puis `kubectl rollout restart deploy/front` : page Version 2 servie par `front-7849f9d89b-p82ct` (pods `front-7849f9d89b-p82ct`, `-6rhv9`) (capture C11).

## Reconstruction (01:20 - 01:21)
- 01:20:33 `kubectl delete ns ex-41123299 --wait` ; 01:21:02 `kubectl apply -f k8s/00-namespace.yaml`, `bash k8s/02-secret.sh < /tmp/pgpw`, `kubectl apply -f k8s/`.
- 01:21:35 Capture C12 : `kubectl get all` (adminer 1/1, api 4/4, front 2/2, worker 1/1, postgres 1/1 ; Services NodePort 30399/31399, api ClusterIP, postgres headless).
- 01:21:40 `./scripts/empreinte.sh 2` : EMPREINTE 2 = `478251a74400` (uid namespace `01d42f84-5a7a-4e8f-bd94-075b798860ca`) (capture C12-empreinte2).

## Exercice 4 - PostgreSQL : StatefulSet et persistance (01:21 - 01:24)
- 01:21:46 Capture C13 : `kubectl get sts,pvc,pv` : PVC `data-postgres-0` Bound vers PV `pvc-f92a937c-524f-454c-9de6-2643c9a8bedc` (1Gi, RWO, standard) ; `postgres-0` Running IP `10.244.0.166`.
- 01:21:52 Table `notes` créée, ligne `Abdou Karime THIAM` insérée (id 1, cree `2026-12-24 01:21:52.766996+00`), SELECT OK.
- 01:22:01 - 01:23:53 Capture C14 : Adminer connecté dans Chrome sur `http://127.0.0.1:31399` (PostgreSQL, serveur `postgres`, utilisateur `isi`, base `isi_41123299`) : page `Select: notes` avec la ligne `Abdou Karime THIAM` ; terminal à gauche (`/api/notes` + `kubectl get pods -o wide`).
- 01:23:57 `kubectl delete pod postgres-0` ; recréation IP `10.244.0.167` ; `SELECT * FROM notes` : ligne id 1 toujours présente (capture C15).

## Exercice 5 - Diagnostic worker (01:24)
- 01:24:14 `./scripts/panne.sh` (PANNE=3) : Pod `worker-f4d5f478d-6xzhl` 0/1 Running, RESTARTS 0, IP 10.244.0.168 ; événement `Warning Unhealthy ... Readiness probe failed: cat: can't open '/tmp/ready': No such file or directory` ; logs `traitement 01:24:15/20/25` (capture C16).
- 01:24:34 Correction : `kubectl apply -f k8s/50-worker.yaml` (readinessProbe `cat /tmp/pret`) : worker 1/1 READY, ancien Pod `worker-868c5b5f9d-9rjvc` conservé, Pod en échec Terminating, logs `traitement` (capture C17).

## Exercice 6 - RBAC et NetworkPolicy (01:24 - 01:25)
- 01:24:50 Capture C18 : `kubectl auth can-i` avec `system:serviceaccount:ex-41123299:auditeur` : list pods = yes, delete pods = no, get secrets = no.
- 01:24:56 Capture C19 : depuis le Pod de test `wget http://api:8080/hostname` -> `wget: download timed out` (bloqué) ; depuis le Pod front -> `api-7dcb4fb5f5-mxgmb` (autorisé) ; `/sante` -> HTTP 200.

## Exercice 7 - Maintenance sans coupure (01:25 - 01:30)
- 01:25:08 Démarrage du générateur de charge (boucle curl toutes les 200 ms vers `http://127.0.0.1:30399/api/hostname`, 900 itérations -> `preuves/charge.log`).
- 01:25:10 `kubectl set env deploy/api VERSION=3` + annotation change-cause, rollout réussi ; 01:25:36 `kubectl rollout restart deploy/front`, rollout réussi.
- 01:25:55 Capture C20-avant : api 4/4, front 2/2, PDB api-pdb minAvailable 3 allowed 1, front-pdb minAvailable 1 allowed 1, nœud Ready.
- 01:26:00 `kubectl drain desktop-control-plane --pod-selector='app in (api,front)' --ignore-daemonsets --delete-emptydir-data --timeout=90s` : nœud cordonné (SchedulingDisabled), 1 Pod api et 1 Pod front évincés puis remplacés en Pending, PDB allowed 0, évictions suivantes refusées (`Cannot evict pod as it would violate the pod's disruption budget`), timeout global 1m30s code 1.
- 01:27:33 Capture C20-pendant (après drain) ; 01:27:38 `kubectl uncordon desktop-control-plane` ; 01:27:54 Capture C20-apres : retour à 4/4 api et 2/2 front, PDB allowed 1, nœud Ready.
- 01:30:40 Fin du générateur : 900 requêtes, `awk '{print $NF}' preuves/charge.log | sort | uniq -c` -> `900 200` (0 échec) ; première ligne `1 01:25:08 api-7dcb4fb5f5-vs7q8 200`, dernière ligne `900 01:30:40 api-6b955b85df-xxxh9 200`.
- 01:30:46 Capture C21 initiale (focus volé par la fenêtre de l'assistant) ; **01:32:43 recapture de `preuves/C21.png`** depuis le même `preuves/charge.log` inchangé, affichant les mêmes valeurs (900 x 200, heure 01:32:43 visible).
- 01:30:50 Fin du premier bloc du journal `script` (`preuves/session.log`, code de sortie 0).

## Mise en conformité - recaptures C01 et C03 (01:52 - 01:53)
- 01:52:57 - 01:53:02 `source scripts/params.sh 41123299`, `kubectl get nodes -o wide`, `cat preuves/empreinte-s1.txt` : recapture plein écran 1920x1080 de `preuves/C01.png` montrant l'invite, l'horloge, les paramètres, le nœud Ready et l'empreinte n° 1 `6e1c01bb9e5d` (uid nœud `e943c114-...`, uid namespace `672931b2-...`).
- 01:53:03 - 01:53:57 `kubectl get secret db-secret -o yaml | sed -E ...` : recapture plein écran 1920x1080 de `preuves/C03.png` avec la valeur base64 du mot de passe remplacée par `<masque>` (dans `data` et dans l'annotation last-applied-configuration), puis décodage de `isi` et `isi_41123299` et longueur du mot de passe = 48.
- Le bloc correspondant est ajouté à la fin de `preuves/session.log` ; la valeur base64 du mot de passe déjà présente dans le journal a été remplacée par `<masque>`.

## Remarque sur l'accès aux NodePorts
Docker Desktop sur ce poste n'a pas publié les NodePorts 30399/31399 sur 127.0.0.1. Les tests HTTP locaux (curl et navigateur) passent par un relais local non versionné sur 127.0.0.1:30399 et 127.0.0.1:31399 vers les Services Kubernetes `front` et `adminer` (via `kubectl proxy`), sans modifier les manifestes. Les Services restent de type NodePort avec les ports 30399 et 31399. Le mot de passe PostgreSQL est conservé hors dépôt dans `/tmp/pgpw` (supprimé après la session) et sa valeur base64 n'apparaît pas dans le dépôt (masquée dans `preuves/session.log` et `preuves/C03.png`).
