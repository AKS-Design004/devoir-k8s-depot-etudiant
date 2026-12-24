# Devoir Kubernetes ISI Dakar - Matricule 41123299

## Identité
- **Nom :** Abdou Karime THIAM
- **Matricule :** 41123299
- **Groupe :** ISI Dakar

## Cluster
- **Outil :** Docker Desktop Kubernetes v1.36.1
- **Contexte :** docker-desktop
- **Nœud :** desktop-control-plane (IP : 172.23.0.3)

## Paramètres (scripts/params.sh 41123299)
- NS=ex-41123299
- API_REPLICAS=4
- API_MEM_LIMIT=160Mi
- NODEPORT_FRONT=30399
- NODEPORT_ADMINER=31399
- DB_NAME=isi_41123299
- COULEUR=slateblue
- PANNE=3
- NOEUD=desktop-control-plane

## Preuves (preuves/)
| Fichier | Description |
|---|---|
| `preuves/empreinte-s1.txt` | EMPREINTE 1 = `6e1c01bb9e5d` (namespace uid 672931b2-ee95-47ef-b431-c2386eb2c28f) |
| `preuves/empreinte-s2.txt` | EMPREINTE 2 = `478251a74400` (après reconstruction, namespace uid 01d42f84-5a7a-4e8f-bd94-075b798860ca) |
| `preuves/session.log` | Journal `script` complet de la session (01:16:38 - 01:30:50 UTC) + bloc ajouté à 01:52:57 - 01:53:58 UTC pour les recaptures C01 et C03 (valeur base64 du mot de passe masquée) |
| `preuves/chronologie.md` | Chronologie détaillée avec heures UTC |
| `preuves/charge.log` | 900 requêtes réelles de l'exercice 7 (900 x HTTP 200, 0 échec) |
| `preuves/C01.png` | Capture écran réelle C01 plein écran 1920x1080 recapturée à 01:53 UTC : params.sh, kubectl get nodes -o wide et empreinte n° 1 (`6e1c01bb9e5d`, preuves/empreinte-s1.txt) |
| `preuves/C02.png` à `preuves/C07.png` | Captures écran réelles C02 à C07 (quota/limitrange, secret C03 avec mot de passe base64 masqué, API, mise à jour défaillante, rollback, HPA) |
| `preuves/C08.png` | Capture C08 : navigateur Chrome (page ISI-Shop sur 127.0.0.1:30399) + terminal |
| `preuves/C09.png`, `C10.png` | Captures C09 (curl /api/hostname) et C10 (EndpointSlices + nslookup) |
| `preuves/C11-avant.png`, `C11.png` | Captures C11 : page avant Version 1 puis après apply + rollout restart Version 2 |
| `preuves/C12.png`, `C12-empreinte2.png` | Captures C12 : kubectl get all après reconstruction et empreinte n° 2 |
| `preuves/C13.png` à `C15.png` | Captures C13 (StatefulSet/PVC/PV), C14 (Adminer connecté, table notes), C15 (persistance après suppression de postgres-0) |
| `preuves/C16.png`, `C17.png` | Captures C16 (diagnostic worker en panne) et C17 (worker 1/1 READY après correction) |
| `preuves/C18.png`, `C19.png` | Captures C18 (RBAC) et C19 (NetworkPolicy : bloqué depuis test, autorisé depuis front) |
| `preuves/C20-avant.png`, `C20-pendant.png`, `C20-apres.png` | Captures C20 : pods/pdb/nœud avant, pendant le drain et après uncordon |
| `preuves/C21.png` | Capture C21 : résumé de charge.log (900 x 200, 0 échec) |

Toutes les captures C01 à C21 sont des captures écran réelles plein écran 1920x1080 prises dans Windows Terminal
(ou Chrome + terminal pour C08 et C14), avec l'horloge de la barre des tâches et l'invite personnalisée
`[HH:MM:SS 41123299@DESKTOP-AA78SG1 devoir-k8s-depot-etudiant]$` visibles.

## Manifestes k8s (11 fichiers)
- `k8s/00-namespace.yaml` à `k8s/60-expert.yaml`
- `k8s/20-front.yaml` : index.html en Version 2
- `k8s/50-worker.yaml` : readinessProbe corrigée (`cat /tmp/pret`)

## Rapport
- `rapport/rapport-41123299.pdf` : 23 pages, page de garde, captures écran C01 à C21 intégrées en images à la place des sorties texte, légendes et réponses Q1.1 à Q7 actualisées avec les valeurs de la session.

## Dépôt
https://github.com/AKS-Design004/devoir-k8s-depot-etudiant/tree/develop
