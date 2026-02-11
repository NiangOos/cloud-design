# Cloud-Design : Demo Terraform avec Docker

## Qu'est-ce que Terraform ?

**Terraform** est un outil d'**Infrastructure as Code (IaC)** cree par HashiCorp.
Il permet de definir, provisionner et gerer une infrastructure via des fichiers de configuration declaratifs (`.tf`).

### Concepts cles

| Concept        | Description                                                    |
|----------------|----------------------------------------------------------------|
| **Provider**   | Plugin qui connecte Terraform a une plateforme (AWS, Docker, GCP...) |
| **Resource**   | Element d'infrastructure a creer (container, reseau, VM...)    |
| **Variable**   | Parametre reutilisable qui rend la config flexible             |
| **Output**     | Valeur affichee apres le deploiement (URL, nom, IP...)         |
| **State**      | Fichier (`terraform.tfstate`) qui enregistre l'etat actuel de l'infra |
| **Plan**       | Apercu des changements avant de les appliquer                  |

### Cycle de vie Terraform

```
terraform init    ->  Telecharge les providers
terraform plan    ->  Montre ce qui va etre cree/modifie/supprime
terraform apply   ->  Applique les changements
terraform destroy ->  Supprime toute l'infrastructure
```

---

## Architecture de la Demo

Cette demo reproduit l'architecture microservices du projet cloud-design **en local** avec Docker,
geree entierement par Terraform :

```
                   Docker Network
          (cloud-design-network)
         ┌──────────────────────────────────┐
         │                                  │
         │  ┌────────────────────────────┐  │
 :3000 ──┼──│      API Gateway           │  │
         │  │   (yoows/api-gateway:v1)   │  │
         │  └─────────┬──────────────────┘  │
         │            │                     │
         │     ┌──────┴──────┐              │
         │     │             │              │
         │  ┌──▼──────────┐ ┌▼───────────┐ │
         │  │inventory-app│ │billing-app │ │
         │  │  (port 8080)│ │ (port 8080)│ │
         │  └──┬──────────┘ └┬───────────┘ │
         │     │             │              │
         │  ┌──▼──────────┐ ┌▼───────────┐ │
         │  │inventory-db │ │billing-db  │ │
         │  │ (PostgreSQL)│ │(PostgreSQL)│ │
         │  │  DB: movies │ │ DB: orders │ │
         │  └─────────────┘ └────────────┘ │
         │                                  │
         └──────────────────────────────────┘
```

- **API Gateway** : point d'entree unique, seul container expose sur le port 3000
- **inventory-app** : microservice de gestion d'inventaire, connecte a inventory-db
- **billing-app** : microservice de facturation, connecte a billing-db
- **inventory-db** : base PostgreSQL (DB: movies), accessible uniquement dans le reseau interne
- **billing-db** : base PostgreSQL (DB: orders), accessible uniquement dans le reseau interne

---

## Pre-requis

- [Docker](https://docs.docker.com/get-docker/) installe et lance
- [Terraform](https://developer.hashicorp.com/terraform/install) installe (v1.0+)

---

## Lancer la Demo

### 1. Initialiser Terraform

```bash
terraform init
```

Terraform telecharge le provider Docker (`kreuzwerker/docker`).

### 2. Visualiser le plan

```bash
terraform plan
```

Terraform affiche toutes les ressources qui seront creees :
- 1 reseau Docker
- 5 images Docker (2 DB + 2 apps + 1 gateway)
- 5 containers
- 2 volumes persistants

### 3. Deployer l'infrastructure

```bash
terraform apply
```

Tapez `yes` pour confirmer. Terraform cree toute l'infrastructure.

### 4. Verifier

```bash
# Voir les containers qui tournent
docker ps

# Tester l'API Gateway
curl http://localhost:3000
```

- **API Gateway** : http://localhost:3000

### 5. Detruire l'infrastructure

```bash
terraform destroy
```

Tapez `yes`. Tout est supprime proprement.

---

## Structure des Fichiers

```
.
├── main.tf            # Provider configuration (Docker)
├── variables.tf       # Input variables (credentials, ports)
├── network.tf         # Docker network (equivalent of a VPC)
├── databases.tf       # PostgreSQL containers + persistent volumes
├── applications.tf    # Inventory & billing app containers
├── gateway.tf         # API Gateway container (single entry point)
├── outputs.tf         # Output values (URLs, container names)
└── README.md
```

---

## Points cles pour la presentation

1. **Declaratif** : on decrit l'etat souhaite, Terraform s'occupe du comment
2. **Idempotent** : relancer `apply` ne change rien si l'infra est deja a jour
3. **Plan** : on voit les changements avant de les appliquer (pas de surprise)
4. **State** : Terraform sait ce qui existe deja grace au fichier d'etat
5. **Modulaire** : chaque fichier gere un aspect de l'infra (reseau, BDD, apps, gateway)
6. **Reproductible** : n'importe qui peut cloner le repo et `apply` pour obtenir la meme infra
7. **Multi-provider** : le meme langage HCL fonctionne pour AWS, GCP, Azure, Docker, etc.

---