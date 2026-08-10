<div align="center">

# 🗳️ Voting App — Déploiement DevOps Automatisé sur GCP

**Pipeline CI/CD complet, sécurisé et zero-trust pour une application 3-tiers conteneurisée**

[![Terraform](https://img.shields.io/badge/Terraform-IaC-844FBA?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Ansible](https://img.shields.io/badge/Ansible-Config%20Mgmt-EE0000?logo=ansible&logoColor=white)](https://www.ansible.com/)
[![GitHub Actions](https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![GCP](https://img.shields.io/badge/Cloud-Google%20Cloud-4285F4?logo=googlecloud&logoColor=white)](https://cloud.google.com/)
[![Docker](https://img.shields.io/badge/Containers-Docker-2496ED?logo=docker&logoColor=white)](https://www.docker.com/)

</div>

---

## 📖 À propos

Ce projet est une démonstration complète d'un pipeline **DevOps moderne et sécurisé**. Il déploie une application de vote multi-conteneurs (*Vote, Result, Worker, Redis, PostgreSQL*) sur **Google Cloud Platform** de manière **entièrement automatisée** — du `git push` jusqu'à la production, sans aucune intervention manuelle.

L'objectif : mettre en pratique les standards de l'industrie — **Infrastructure as Code**, **gestion de configuration**, **CI/CD** et **sécurité Zero-Trust (OIDC)**.

---

## 🏗️ Architecture

```mermaid
flowchart LR
    A[git push main] --> B[GitHub Actions]
    B -->|OIDC / WIF| C[GCP Auth]
    C --> D[Terraform]
    D -->|provisionne| E[VPC + Firewall]
    D -->|provisionne| F[VM Compute Engine]
    D -->|provisionne| G[Cloud SQL]
    D --> H[Ansible Dynamic Inventory]
    H -->|découvre via label role=web| F
    H -->|SSH + configure| F
    F --> I[Docker Compose]
    I --> J[Vote :8080]
    I --> K[Result :8081]
    I --> L[Worker]
    I --> M[(Redis)]
    I --> N[(PostgreSQL)]
```

### Les 3 couches

| Couche | Détail |
|---|---|
| **🐳 Application** | 5 micro-services : Vote (Python/Flask, :8080), Result (Node.js, :8081), Worker (.NET), Redis (file d'attente), PostgreSQL (persistance) |
| **☁️ Infrastructure GCP** | VPC isolé + firewall strict (22/8080/8081 uniquement), VM Compute Engine (Debian 12), Cloud SQL managé |
| **⚙️ Pipeline CI/CD** | Workflow GitHub Actions déclenché à chaque push sur `main` |

---

## 🔄 Flux de déploiement

1. **Déclencheur** — `git push` sur `main` lance le workflow GitHub Actions.
2. **Auth sécurisée (OIDC)** — GitHub s'authentifie via *Workload Identity Federation*. Aucune clé JSON statique : jeton temporaire valide 1h.
3. **Provisionnement (Terraform)** — lit le state distant (GCS), crée/met à jour VPC, firewall, VM et base de données ; injecte la clé SSH publique et le label `role=web`.
4. **Découverte (inventaire dynamique)** — Ansible interroge l'API GCP pour localiser automatiquement la VM taguée `role=web`.
5. **Configuration & déploiement (Ansible)** — connexion SSH, installation de Docker, synchronisation du code, `docker compose up`.

---

## 🔒 Sécurité & bonnes pratiques

- **Workload Identity Federation (OIDC)** — zéro secret à longue durée de vie.
- **Moindre privilège (IAM)** — Service Account dédié `terraform-deployer`, rôles strictement scopés.
- **Inventaire dynamique** — aucune IP codée en dur, découverte via labels GCP.
- **Remote state sécurisé** — Terraform state dans un bucket GCS avec locking (anti-corruption sur déploiements parallèles).
- **Séparation des responsabilités** — Terraform = infrastructure immuable, Ansible = configuration mutable.

---

## 🛠️ Stack technique

| Outil | Rôle |
|---|---|
| **Terraform** | Provisionne réseau, VM et base de données sur GCP |
| **Ansible** | Configure la VM (Docker) et déploie l'application |
| **GitHub Actions** | Orchestre le pipeline CI/CD de bout en bout |
| **Docker** | Conteneurise les composants de l'application |
| **GCP** | Compute Engine, VPC, Cloud SQL, IAM |

---

## 📂 Structure du dépôt

```
.
├── .github/
│   └── workflows/
│       └── deploy.yml          # Pipeline CI/CD (GitHub Actions)
├── ansible/
│   ├── inventory/
│   │   └── gcp_compute.yml     # Plugin d'inventaire dynamique GCP
│   └── playbooks/
│       └── deploy.yml          # Playbook d'installation Docker + déploiement
├── terraform/
│   ├── environments/
│   │   └── dev/
│   │       ├── main.tf         # Point d'entrée appelant les modules
│   │       └── variables.tf    # Variables de l'environnement
│   └── modules/
│       ├── compute/            # Module de création de la VM
│       ├── network/            # Module VPC + Firewalls
│       └── sql/                # Module base de données
└── (Code applicatif)           # docker-compose.yml + sources des micro-services
```

---

## 🚀 Reproduire ce projet

### 1. Cloner le dépôt

```bash
git clone https://github.com/taibi1995/devops-voting-app.git
cd devops-voting-app
```

### 2. Prérequis infrastructure

- Un compte GCP avec projet actif (billing activé)
- APIs activées : `Compute Engine`, `Cloud SQL`, `Storage`, `IAM`, `Secret Manager`
- Un bucket GCS pour le Terraform remote state
- Une configuration Workload Identity Federation (OIDC) entre le dépôt GitHub et GCP

### 3. Secrets GitHub

Dans **Settings → Secrets and variables → Actions**, ajouter :

| Secret | Description |
|---|---|
| `PROJECT_ID` | ID du projet GCP |
| `WIF_PROVIDER` | Identifiant complet du Workload Identity Pool Provider |
| `GCP_SSH_PUB_KEY` | Clé publique SSH pour l'utilisateur `ansible` |
| `GCP_SSH_KEY` | Clé privée SSH correspondante pour le runner GitHub Actions |

### 4. Déployer

```bash
git push origin main
```

Le pipeline se déclenche automatiquement. Une fois terminé, l'application est disponible sur l'IP publique de la VM :

- 🗳️ **Vote** → `http://<IP_VM>:8080`
- 📊 **Résultats** → `http://<IP_VM>:8081`

---

## 🧠 Compétences démontrées

- ✅ Conception de modules Terraform modulaires et réutilisables
- ✅ Gestion de configuration Ansible (playbooks, rôles, inventaire dynamique)
- ✅ Pipelines CI/CD complexes et séquencés (GitHub Actions)
- ✅ Sécurité cloud avancée (OIDC, IAM, moindre privilège)
- ✅ Débogage d'intégrations multi-outils (Terraform ↔ GCP ↔ Ansible ↔ GitHub)
- ✅ Conteneurisation avec Docker Compose

---

<div align="center">

### 👤 Auteur

**Taibi** — [Portfolio](https://taibi1995.github.io) · [GitHub](https://github.com/taibi1995)

</div>
