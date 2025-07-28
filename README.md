# Cloud-Design

## 🌐 Project Overview

This project is part of the **Cloud-Design** challenge, which aims to demonstrate DevOps and cloud skills by deploying a scalable, secure, and observable microservices-based architecture on **Amazon Web Services (AWS)**.

## 🎯 Objectives

- Provision AWS infrastructure using **Terraform (IaC)**
- Deploy containerized microservices to an **Amazon EKS (Kubernetes)** cluster
- Implement service discovery, scaling, and secure inter-service communication
- Secure databases and sensitive components using VPC and Kubernetes secrets
- Implement **monitoring**, **logging**, and **cost-effective** auto-scaling
- Use **AWS Cognito** (or similar) to manage authentication for public endpoints

---

## ⚙️ Microservices Architecture

The architecture is composed of the following services:

| Service           | Description                                      | Port  |
|-------------------|--------------------------------------------------|-------|
| `inventory-db`    | PostgreSQL database for inventory                | 5432  |
| `billing-db`      | PostgreSQL database for billing                  | 5432  |
| `inventory-app`   | Microservice for managing inventory data         | 8080  |
| `billing-app`     | Microservice that processes billing requests     | 8080  |
| `rabbitmq`        | Message broker used for asynchronous processing  | 5672  |
| `api-gateway`     | Central API Gateway that routes incoming requests| 3000  |

All microservices are deployed as **containers** inside the Kubernetes cluster.

---

## 🛠️ Tools & Technologies

- **AWS**
  - EKS (Elastic Kubernetes Service)
  - IAM, VPC, Subnets, LoadBalancer, ACM (planned)
  - AWS Cognito (planned)
- **Terraform** – Provision infrastructure (EKS, VPC, networking)
- **Docker** – Containerization of each microservice
- **Kubernetes** – Deployment, scaling, and service management
- **RabbitMQ** – Messaging queue for decoupled communication
- **Prometheus & Grafana** – (Planned) Monitoring and metrics
- **Kubernetes Secrets** – Store database and service credentials securely

---

## 🧱 Infrastructure Diagram

![architecture-diagram](./images/cloud-design-architecture.png) <!-- You should add a real diagram here -->

---

## 🚀 Deployment Steps

### 1. Clone the Repository

```bash
git clone https://github.com/your-repo/cloud-design.git
cd cloud-design
````

### 2. Deploy the Infrastructure

Make sure you have `terraform` and `kubectl` installed and configured.

```bash
terraform init
terraform apply
```

This will provision:

* VPC with public and private subnets
* EKS cluster with a managed node group
* Security groups and IAM roles

### 3. Configure `kubectl` Context

```bash
aws eks --region us-east-1 update-kubeconfig --name cloud-design
```

### 4. Apply Kubernetes Manifests

```bash
kubectl apply -f Manifests/secrets/
kubectl apply -f Manifests/
```

---

## 🔐 Security

* **Secrets**: All passwords, database URLs, and tokens are stored securely using Kubernetes Secrets.
* **Private Databases**: Both PostgreSQL services are only accessible within the cluster.
* **API Gateway**: To be secured via HTTPS (via AWS Certificate Manager) and authenticated with AWS Cognito.
* **Network Isolation**: Apps run in private subnets behind a VPC.

---

## 📈 Monitoring & Observability (Planned)

* Integrate **Prometheus** and **Grafana** using Helm charts or Kubernetes manifests.
* Use **AWS CloudWatch** for node-level and infrastructure logs.
* Optionally set up the **ELK Stack** for application-level logging.

---

## 📦 Auto-Scaling & Load Balancing

* **Horizontal Pod Autoscaler (HPA)** is enabled for `api-gateway` and `inventory-app`
* CPU usage is monitored to trigger pod scaling
* The API Gateway is exposed via a **LoadBalancer**

---

## 🧪 Testing Checklist

* [x] Microservices deployed successfully in EKS
* [x] Databases are reachable from their corresponding apps
* [x] RabbitMQ handles billing queues correctly
* [x] Horizontal scaling is functional
* [ ] Cognito authentication in place
* [ ] Monitoring dashboards available
* [ ] API exposed via HTTPS with valid SSL certificate

---

## 🧾 Role Play Preparation

Be ready to explain:

* Why you chose EKS over ECS
* How VPC architecture ensures security and isolation
* How Terraform modules promote reusability and maintainability
* Cost optimization strategies (auto-scaling, node sizing, cleanup)
* Plans for observability and failure recovery

---

## 📋 Future Improvements

* Add **AWS Cognito** authentication to public services
* Integrate **HTTPS via AWS ACM**
* Implement full **CI/CD pipeline** with GitHub Actions
* Enable **PodDisruptionBudgets** and **Node Affinity Rules**

---

## 👨‍💻 Author

Cloud & DevOps Engineer 🇸🇳 Based in Senegal
* **niangoos** [@niangoos](https://github.com/niangoos)
* **yoows** [@yoows](https://github.com/yoows)



