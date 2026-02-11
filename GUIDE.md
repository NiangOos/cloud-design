# Guide Complet : Comprendre Terraform

## Qu'est-ce que Terraform ?

**Terraform** est un outil d'**Infrastructure as Code (IaC)** cree par HashiCorp.
Au lieu de cliquer dans une interface ou taper des commandes manuelles,
on ecrit du code qui decrit l'infrastructure souhaitee. Terraform se charge de la creer, la modifier ou la supprimer.

---

## Les concepts cles de Terraform

### 1. Le Provider (le "connecteur")

Le provider est le **driver** de Terraform. Il connecte Terraform a une plateforme.
On change de provider = on change de plateforme. Mais la syntaxe reste la meme.

```hcl
# Parler a AWS
provider "aws" {
  region = "us-east-1"
}

# Parler a Docker (notre demo)
provider "docker" {}

# Parler a Google Cloud
provider "google" {
  project = "mon-projet"
}
```

**Tu apprends UNE syntaxe, tu geres N'IMPORTE quelle plateforme.**

### 2. Les Resources

Chaque bloc `resource` cree UN element d'infrastructure. Terraform sait le creer, le modifier et le supprimer.

```hcl
resource "docker_container" "inventory_db" {
  name  = "inventory-database"
  image = docker_image.inventory_db.image_id
}
```

### 3. Les Variables

Rendent la config flexible et reutilisable. On peut les ecraser sans toucher au code :

```hcl
variable "inventory_db_password" {
  description = "Password for the inventory database"
  type        = string       # Types : string, number, bool, list, map
  default     = "inventory"  # Valeur par defaut
  sensitive   = true         # Masque la valeur dans les logs
}
```

```bash
# Ecraser une variable a l'execution
terraform apply -var="gateway_port=9090"
```

### 4. Les Outputs

Le "return value" de ton infra. S'affichent apres `terraform apply`.

```hcl
output "api_gateway_url" {
  value = "http://localhost:${var.gateway_port}"
}
```

### 5. Le State

Le fichier `terraform.tfstate` est le **cerveau** de Terraform. Il enregistre tout ce qui existe.
C'est grace a lui que Terraform sait :
- Ce qu'il a deja cree
- Ce qu'il doit modifier
- Ce qu'il doit supprimer

### 6. Les Dependances

Deux types :

```hcl
# IMPLICITE : Terraform comprend seul (via la reference)
resource "docker_container" "inventory_db" {
  image = docker_image.inventory_db.image_id  # → cree d'abord l'image
  networks_advanced {
    name = docker_network.app_network.id      # → cree d'abord le reseau
  }
}

# EXPLICITE : on le dit manuellement
resource "docker_container" "inventory_app" {
  depends_on = [docker_container.inventory_db]  # → cree d'abord la DB
}
```

### 7. Le Cycle de Vie

```
terraform init    →  Telecharge les providers
terraform plan    →  Montre ce qui VA se passer (sans rien faire)
terraform apply   →  Execute les changements
terraform destroy →  Supprime TOUT ce que Terraform a cree
```

---

## Projet original (AWS) vs Demo (Docker)

### Ce qui a change et pourquoi

Sur la branche `main`, Terraform parlait a **AWS** (le cloud).
Sur la branche `demo`, Terraform parle a **Docker** (ta machine locale).
**Le langage Terraform (HCL) reste exactement le meme.**

| Composant | AWS (main) | Docker (demo) | Meme concept ? |
|---|---|---|---|
| Reseau | VPC + subnets + NAT gateway | `docker_network` | Oui : isolation des services |
| Bases de donnees | Containers dans EKS | `docker_container` | Oui : PostgreSQL dans les deux cas |
| Apps | Deployments Kubernetes | `docker_container` | Oui : memes images Docker |
| Gateway | LoadBalancer AWS | `docker_container` avec `ports` | Oui : point d'entree unique |
| Stockage | PersistentVolumeClaim (EBS) | `docker_volume` | Oui : donnees persistantes |
| Secrets | Kubernetes Secrets (chiffres) | Variables `sensitive` | Simplifie pour la demo |

### Comparaison concrete

#### Le Reseau

```hcl
# AVANT (AWS) — vpc.tf : complexe, couteux
module "vpc" {
  source          = "terraform-aws-modules/vpc/aws"
  cidr            = "10.0.0.0/16"
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets  = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
  enable_nat_gateway = true
}

# APRES (Docker) — network.tf : simple, gratuit, meme principe
resource "docker_network" "app_network" {
  name = "${var.project_name}-network"
}
```

Dans les deux cas : les DB ne sont pas accessibles depuis l'exterieur, les containers communiquent par nom DNS interne.

#### Les Bases de Donnees

```hcl
# APRES (Docker) — databases.tf
resource "docker_container" "inventory_db" {
  name  = "inventory-database"
  image = docker_image.inventory_db.image_id

  env = [
    "DB_USER=${var.inventory_db_user}",
    "DB_PASSWORD=${var.inventory_db_password}",
    "DB_NAME=${var.inventory_db_name}",
  ]

  volumes {
    volume_name    = docker_volume.inventory_db_data.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name = docker_network.app_network.id
  }

  # Pas de bloc "ports" = pas accessible de l'exterieur (prive)
}
```

#### L'API Gateway

```hcl
# APRES (Docker) — gateway.tf
resource "docker_container" "api_gateway" {
  ports {
    internal = 3000
    external = var.gateway_port  # SEUL container expose
  }

  depends_on = [
    docker_container.inventory_app,
    docker_container.billing_app,
  ]
}
```

### Ce qu'on a supprime

| Fichier AWS | Pourquoi |
|---|---|
| `eks-cluster.tf` | EKS = Kubernetes manage sur AWS. On utilise Docker directement |
| `cognito.tf` | Authentification AWS. Hors scope |
| `sci.tf` | EBS CSI driver, specifique a AWS/K8s |
| `MANIFESTS/` | Fichiers YAML Kubernetes. Terraform gere tout directement |
| `terraform.tfstate` | State de l'ancienne infra AWS |

**Difference cle** : sur `main`, Terraform ne gerait que l'infra AWS et les apps etaient deployees **separement** avec `kubectl`. Sur `demo`, Terraform gere **tout** (reseau + volumes + containers).

---

## Terraform vs Kubernetes (kubectl)

### L'analogie de l'immeuble

| | Terraform | kubectl / Kubernetes |
|---|---|---|
| **Role** | Le **constructeur** | Le **gestionnaire** de l'immeuble |
| **Il fait quoi** | Construit le batiment, pose les murs, branche l'electricite | Gere les locataires : qui habite ou, combien de places, les remplacer s'ils partent |

### Dans le projet original

```
terraform apply                      ← Etape 1 : Cree la boite
   └─→ Cree le cluster EKS             (la machine vide)
       Cree le VPC                      (le reseau)
       Cree les roles IAM              (les permissions)

       ... le cluster existe mais il est VIDE.

kubectl apply -f MANIFESTS/          ← Etape 2 : Remplit la boite
   └─→ Deploie inventory-app
       Deploie billing-app
       Deploie les databases
       Configure le scaling, les secrets
```

**Terraform cree la boite. kubectl remplit la boite.**

### Ce que Kubernetes faisait que Docker seul ne fait pas

Les `MANIFESTS/` contenaient des instructions pour :

**Auto-scaling** : si le CPU depasse 60%, K8s lance de nouvelles instances automatiquement
```
Charge normale :  [inventory-app]                                    → 1 instance
Pic de trafic  :  [inventory-app] [inventory-app] [inventory-app]    → 3 instances
```

**Self-healing** : si un container crash, K8s le relance automatiquement. Docker seul : il reste mort.

**Rolling Updates** : mise a jour sans interruption de service
```
v1 running:   [app-v1] [app-v1] [app-v1]
Update v2:    [app-v1] [app-v1] [app-v2]   ← lance v2
              [app-v1] [app-v2] [app-v2]   ← migre progressivement
              [app-v2] [app-v2] [app-v2]   ← fini, zero downtime
```

**Service Discovery** : un nom DNS stable meme si le container change d'IP ou est replique en plusieurs instances

**Secrets** : credentials chiffres et centralises (pas en clair comme dans notre demo)

### Comparaison des capacites

```
                       Terraform    kubectl/K8s
                       ─────────    ───────────
Creer un cluster          oui          non
Creer un VPC/reseau       oui          non
Gerer les permissions     oui          non
Deployer une app          basique      oui
Auto-scaling              non          oui
Self-healing              non          oui
Rolling updates           non          oui
Detruire toute l'infra    oui          non
Multi-cloud               oui          non
```

### Les 3 niveaux

```
Niveau 1 — INFRASTRUCTURE   ← Terraform
   "Je veux un cluster de 3 machines dans un reseau prive"

Niveau 2 — ORCHESTRATION    ← Kubernetes (via kubectl)
   "Lance 3 copies de mon app, repare-les si elles crashent"

Niveau 3 — APPLICATION      ← Le code (Node.js, Go, etc.)
   "Quand je recois GET /movies, retourne la liste"
```

**Terraform ne remplace pas Kubernetes. Ils sont complementaires.**

---

## Comment tester et voir l'infra pendant la demo

### 1. `terraform plan` — Voir AVANT de creer

```bash
terraform plan
```
```
+ docker_network.app_network          will be created
+ docker_container.inventory_db       will be created
+ docker_container.inventory_app      will be created
+ docker_container.billing_db         will be created
+ docker_container.billing_app        will be created
+ docker_container.api_gateway        will be created

Plan: 12 to add, 0 to change, 0 to destroy.
```

### 2. `terraform apply` — Tout creer

```bash
terraform apply    # Tapez "yes"
```

### 3. Verifier que tout tourne

```bash
docker ps                                    # Voir les 5 containers
docker network ls | grep cloud-design        # Voir le reseau
docker volume ls | grep cloud-design         # Voir les volumes
```

### 4. Tester l'API

```bash
# Creer un film
curl -X POST http://localhost:3000/api/movies \
  -H "Content-Type: application/json" \
  -d '{"title": "Inception", "description": "A mind-bending thriller"}'

# Lister les films
curl http://localhost:3000/api/movies
```

### 5. Explorer le state

```bash
terraform state list                              # Toutes les ressources
terraform state show docker_container.inventory_db # Details d'une ressource
```

### 6. Montrer l'idempotence

```bash
terraform apply
# "No changes. Your infrastructure matches the configuration."
# Relancer apply ne change rien si tout est deja a jour.
```

### 7. Modifier une variable en live

```bash
terraform apply -var="gateway_port=9090"
# Terraform modifie UNIQUEMENT le container api-gateway.
# Changement chirurgical : il ne touche pas aux autres.

curl http://localhost:9090/api/movies   # Nouveau port
```

### 8. Tout detruire

```bash
terraform destroy   # Tapez "yes"
docker ps           # Plus rien. Nettoyage total.
```

---

## Les 7 proprietes de Terraform a retenir

1. **Declaratif** : on decrit l'etat souhaite, Terraform s'occupe du comment
2. **Idempotent** : relancer `apply` ne change rien si l'infra est deja a jour
3. **Plan** : on voit les changements avant de les appliquer (pas de surprise)
4. **State** : Terraform se souvient de tout ce qu'il a cree
5. **Modulaire** : chaque fichier gere un aspect de l'infra
6. **Reproductible** : n'importe qui peut cloner et `apply` pour obtenir la meme infra
7. **Multi-provider** : un seul langage pour AWS, GCP, Azure, Docker, etc.

---

## Script de demo (15-20mn)

| Etape | Commande | Ce que tu expliques | Duree |
|---|---|---|---|
| Intro | Slides/oral | C'est quoi Terraform, IaC, providers | 5mn |
| Init | `terraform init` | Telecharge le provider Docker | 1mn |
| Plan | `terraform plan` | Preview avant execution | 2mn |
| Apply | `terraform apply` | Cree toute l'infra | 2mn |
| Verif | `docker ps` + `curl` | Tout fonctionne | 3mn |
| State | `terraform state list` | Terraform se souvient | 1mn |
| Idempotence | `terraform apply` | Rien ne change | 1mn |
| Modification | `apply -var=...` | Changement chirurgical | 2mn |
| Destroy | `terraform destroy` | Nettoyage total | 1mn |
| Q&A | | Questions des eleves | 5mn |

---

## Resume en une phrase

> On a remplace le **provider AWS** par le **provider Docker** pour reproduire la meme architecture
> (gateway → apps → databases) en local. Le provider change, les concepts Terraform restent les memes.
