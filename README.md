🚀 Déploiement Automatisé d'une Application 3-Tiers sur GCP (Projet DevOps)

Ce projet est une démonstration complète d'un pipeline DevOps moderne et sécurisé. Il déploie une application de vote multi-conteneurs (Vote, Result, Worker, Redis, PostgreSQL) sur Google Cloud Platform (GCP) de manière entièrement automatisée.

L'objectif principal est de mettre en pratique les standards de l'industrie : Infrastructure as Code (IaC), gestion de configuration, automatisation CI/CD et sécurité Zero-Trust (OIDC).

TerraformAnsibleGitHub ActionsGCPDocker
🏗️ Architecture du Projet

Le projet repose sur une architecture 3-tiers conteneurisée, déployée sur une infrastructure cloud provisionnée à la demande.
1. L'Application (Docker Compose)

Une application de vote distribuée composée de 5 micro-services :

    Frontend Vote (Python/Flask) : Interface de vote sur le port 8080.
    Frontend Result (Node.js) : Interface des résultats sur le port 8081.
    Worker (.NET) : Consomme les votes dans Redis et les enregistre dans PostgreSQL.
    Redis : File d'attente en mémoire pour les votes.
    PostgreSQL : Base de données persistante.

2. L'Infrastructure Cloud (GCP)

    VPC : Réseau privé isolé avec pare-feu strict (ouverture des ports 22, 8080, 8081 uniquement).
    Compute Engine : Machine virtuelle Debian 12 hébergeant les conteneurs Docker.
    Cloud SQL : Instance PostgreSQL managée (provisionnée pour l'évolution future).

3. Le Pipeline CI/CD (GitHub Actions)

Un workflow unique qui s'exécute à chaque git push sur la branche main.
⚙️ Le Flux de Déploiement (Comment ça marche ?)

La philosophie de ce projet est l'automatisation totale. Du commit de code jusqu'au serveur en production, aucune action manuelle n'est requise.

    Déclencheur : Un git push sur la branche main lance le workflow GitHub Actions.
    Authentification Sécurisée (OIDC) : GitHub Actions s'authentifie à GCP via Workload Identity Federation. Aucune clé JSON statique n'est utilisée ; GitHub obtient un jeton d'accès temporaire (valide 1h).
    Provisionnement (Terraform) : 
        Terraform lit l'état de l'infrastructure stocké dans un bucket GCS (Remote State).
        Il crée ou met à jour le VPC, les pare-feu, la VM et la base de données.
        Il injecte la clé publique SSH dans la VM et lui attribue le label role=web.
    Découverte (Inventaire Dynamique) : Ansible interroge l'API GCP pour trouver automatiquement l'IP de la VM portant le label role=web.
    Configuration & Déploiement (Ansible) : 
        Ansible se connecte en SSH à la VM.
        Il installe Docker et les dépendances système.
        Il synchronise le code source de l'application vers la VM.
        Il lance la construction et le démarrage des conteneurs via docker compose.

🔒 Sécurité et Bonnes Pratiques

Ce projet intègre les bonnes pratiques attendues d'un ingénieur DevOps :

    Workload Identity Federation (OIDC) : Suppression totale des secrets à longue durée de vie. GitHub prouve son identité à GCP via OIDC.
    Moindre Privilège (IAM) : Un Service Account GCP dédié (terraform-deployer) est utilisé avec des rôles strictement limités (Compute Admin, SQL Admin, etc.).
    Inventaire Dynamique : Aucune adresse IP n'est codée en dur. Les serveurs sont découverts dynamiquement via les labels GCP.
    Remote State Sécurisé : L'état Terraform n'est pas en local. Il est stocké dans un bucket Google Cloud Storage avec gestion du verrouillage (locking) pour prévenir les corruptions lors de déploiements parallèles.
    Séparation des préoccupations : Terraform gère l'infrastructure immuable (le "hardware"), Ansible gère la configuration mutable (le "software").

🛠️ Stack Technique
Outil	Rôle dans le projet
Terraform	Provisionne le réseau, la VM et la base de données sur GCP.
Ansible	Configure la VM (installe Docker) et déploie l'application.
GitHub Actions	Orchestre le pipeline CI/CD de bout en bout.
Docker	Conteneurise les différents composants de l'application.
GCP	Fournisseur Cloud (Compute Engine, VPC, Cloud SQL, IAM).
📂 Structure du Dépôt

.├── .github/│   └── workflows/│       └── deploy.yml          # Pipeline CI/CD (GitHub Actions)├── ansible/│   ├── inventory/│   │   └── gcp_compute.yml     # Plugin d'inventaire dynamique GCP│   └── playbooks/│       └── deploy.yml          # Playbook d'installation de Docker et déploiement├── terraform/│   ├── environments/│   │   └── dev/│   │       ├── main.tf         # Point d'entrée appelant les modules│   │       └── variables.tf    # Variables de l'environnement│   └── modules/│       ├── compute/            # Module de création de la VM│       ├── network/            # Module de création du VPC et Firewalls│       └── sql/                # Module de création de la base de données└── (Code Applicatif)           # Docker-compose.yml et sources des micro-services

🚀 Comment reproduire ce projet ?

Si vous souhaitez cloner et tester ce projet, voici les prérequis :

    Cloner le dépôt
    bash
     
      
     
     
    git clone https://github.com/taibi1995/devops-voting-app.git
    cd devops-voting-app
     
     

    Pré-requis infrastructure
         Un compte GCP avec un projet activé (Billing activé).
         Les APIs GCP suivantes activées : Compute Engine, Cloud SQL, Storage, IAM, Secret Manager.
         Un bucket GCS créé pour stocker le Terraform State.
         Une configuration Workload Identity Federation (OIDC) entre votre dépôt GitHub et GCP.

    Configuration des Secrets GitHub
    Dans les paramètres du dépôt GitHub, ajouter les secrets suivants :
         PROJECT_ID : L'ID de votre projet GCP.
         WIF_PROVIDER : L'identifiant complet du fournisseur Workload Identity Pool.
         GCP_SSH_PUB_KEY : La clé publique SSH pour l'utilisateur ansible.
         GCP_SSH_KEY : La clé privée SSH correspondante pour le runner GitHub Actions.

    Exécution
    Poussez une modification sur la branche main. Le pipeline se déclenchera automatiquement. Une fois terminé, l'application sera disponible sur l'IP publique de la VM GCP (port 8080 pour voter, 8081 pour les résultats).

🧠 Compétences acquises / Démontrées

     Conception et écriture de modules Terraform modulaires et réutilisables.
     Gestion de configuration avec Ansible (Playbooks, rôles, gestion d'inventaire dynamique).
     Création de pipelines CI/CD complexes et séquencés avec GitHub Actions.
     Implémentation de stratégies de sécurité Cloud avancées (OIDC, IAM, Moindre privilège).
     Débogage d'intégrations multi-outils (Terraform <-> GCP <-> Ansible <-> GitHub).
     Compréhension de la conteneurisation avec Docker Compose.

👤 Auteur

Taibi
