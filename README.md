# Devoir Kubernetes — DevOps avancé (M2 / Ingénieur 2, ISI Dakar)

| Champ | À compléter |
|---|---|
| Nom et prénom | |
| Matricule | |
| Cluster utilisé | Rancher Desktop / Docker Desktop |
| Empreinte n° 1 (début) | |
| Empreinte n° 2 (après reconstruction) | |

> Le sujet complet (consignes, exercices, barème) est fourni par l'enseignant.
> Ce dépôt contient les scripts dont vous avez besoin. **Ne modifiez pas `scripts/`.**

## Démarrer

Terminal **bash** obligatoire : WSL2 (Ubuntu) sous Windows, `bash` sous macOS, terminal standard sous Linux.
Kubernetes doit être activé dans Rancher Desktop (recommandé) ou Docker Desktop.

```bash
git clone https://github.com/<votre-compte>/devoir-k8s-<matricule>.git
cd devoir-k8s-<matricule>
git config user.name "Prénom NOM"; git config user.email "vous@exemple.sn"
script -q preuves/session.log                 # journal : obligatoire, à garder ouvert
source scripts/params.sh <matricule>          # paramètres personnels + invite personnalisée
./scripts/setup-cluster.sh                     # StorageClass + metrics-server
kubectl apply -f k8s/00-namespace.yaml
./scripts/empreinte.sh 1
```

Reconstruction (fin de l'exercice 3) :

```bash
kubectl delete ns $NS --wait
kubectl apply -f k8s/00-namespace.yaml && bash k8s/02-secret.sh && kubectl apply -f k8s/
./scripts/empreinte.sh 2
```

Vous pouvez commiter depuis le journal. À la fin, tapez `exit` pour fermer le journal, puis faites le dernier commit.

## Organisation du dépôt

| Dossier | Contenu |
|---|---|
| `scripts/` | scripts fournis (paramètres, préparation, empreinte, panne) |
| `k8s/` | **vos** manifestes, un fichier par exercice, préfixés : `00-`, `01-`, `02-`, `10-`, `20-`, `30-`, `40-`, `41-`, `50-`, `60-` |
| `preuves/` | journaux `session-*.log`, `empreinte-s*.txt`, `charge.log`, `chronologie.md` |
| `rapport/` | `rapport-<matricule>.pdf` (captures + réponses) |

## Règles de commit

- Au moins **un commit par exercice**, message `exN : …`, poussé immédiatement (`git push`).
- Poussez régulièrement : seuls les commits poussés pendant le créneau comptent.
- Aucun mot de passe ni jeton dans le dépôt.
- Le dernier commit porte le tag `rendu` : `git tag rendu && git push --tags`.
