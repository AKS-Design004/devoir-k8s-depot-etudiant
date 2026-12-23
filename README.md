# Devoir Kubernetes ISI Dakar - Matricule 41123299

## Identité
- **Nom :** Abdou Karime THIAM
- **Matricule :** 41123299
- **Groupe :** ISI Dakar

## Cluster
- **Outil :** Docker Desktop Kubernetes v1.36.1
- **Contexte :** docker-desktop
- **Nœud :** desktop-control-plane (IP: 172.23.0.2)

## Paramètres (depuis scripts/params.sh)
- NS=ex-41123299
- API_REPLICAS=4
- API_MEM_LIMIT=160Mi
- NODEPORT_FRONT=30399
- NODEPORT_ADMINER=31399
- DB_NAME=isi_41123299
- COULEUR=slateblue
- PANNE=3
- NOEUD=desktop-control-plane

## Branche Git
- **Branche :** develop
- **Tag final :** rendu
- **Commits :** 6 commits (ex0 à chore: proof files)

## Preuves (preuves/)
| Fichier | Description |
|---|---|
| `preuves/empreinte-s1.txt` | EMPREINTE 1 = `6c85c8640714` |
| `preuves/empreinte-s2.txt` | EMPREINTE 2 = `bea6d6499539` |
| `preuves/session.log` | Journal complet session |
| `preuves/chronologie.md` | Chronologie détaillée |
| `preuves/charge.log` | Log génération charge |
| `preuves/C01.txt` → `C21.txt` | Captures kubectl (21 captures) |

## Manifestes k8s (7 fichiers)
- `k8s/00-namespace.yaml` à `k8s/60-expert.yaml`

## Notes importantes
- **NetworkPolicy :** Docker Desktop n'applique pas NetworkPolicy (Q6)
- **PANNE=3 :** Worker créé `/tmp/pret` au lieu de `/tmp/ready`, corrigé en readinessProbe `cat /tmp/pret`
- **Identity :** Toujours présente dans tous les manifests et captures

## Lien vers le dépôt
https://github.com/AKS-Design004/devoir-k8s-depot-etudiant/tree/develop
