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
| `preuves/empreinte-s1.txt` | EMPREINTE 1 = `9a582366862b` (namespace uid 4920d7e2-...) |
| `preuves/empreinte-s2.txt` | EMPREINTE 2 = `fcef9c8ce6f1` (après reconstruction, namespace uid c72a782c-...) |
| `preuves/session.log` | Journal `script` complet de la session (commandes et sorties réelles, 24/12/2026) |
| `preuves/chronologie.md` | Chronologie détaillée avec heures UTC |
| `preuves/charge.log` | 381 requêtes réelles de l'exercice 7 (381 x HTTP 200, 0 échec) |
| `preuves/C01.png` | Capture écran C01 (params.sh + kubectl get nodes) |

## Manifestes k8s (11 fichiers)
- `k8s/00-namespace.yaml` à `k8s/60-expert.yaml`
- `k8s/20-front.yaml` : index.html en Version 2
- `k8s/50-worker.yaml` : readinessProbe corrigée (`cat /tmp/pret`)

## Rapport
- `rapport/rapport-41123299.pdf` : page de garde, captures C01 à C21 (sorties réelles), réponses aux questions.

## Dépôt
https://github.com/AKS-Design004/devoir-k8s-depot-etudiant/tree/develop
