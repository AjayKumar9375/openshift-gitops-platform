# OpenShift GitOps Platform

A complete, GitHub-ready DevOps project that demonstrates a production-like OpenShift delivery platform using Jenkins, ArgoCD, Terraform, Helm, Docker, RBAC, SCC, Routes, ConfigMaps, Secrets, probes, HPA, rollback, and config-drift simulation.

This project is designed for DevOps resume and interview discussion around OpenShift OCP 4.x, Jenkins CI/CD, ArgoCD GitOps, Terraform on AWS, Docker, Helm, Prometheus, Grafana, ELK, RBAC, SCC, and Bash automation.

## Real-World Problem Statement

Teams often deploy applications manually, update cluster resources directly, and struggle to recover quickly when releases fail. This project shows how to standardize application delivery on OpenShift by combining CI/CD, GitOps, secure platform resources, health checks, autoscaling, and rollback workflows.

The goal is to automate manual deployment steps, enable controlled rollback, reduce configuration drift, and keep OpenShift workloads aligned with Git.

## Architecture Overview

```text
Developer -> GitHub -> Jenkins -> Docker Image Registry -> OpenShift

GitHub Manifests/Helm -> ArgoCD -> OpenShift Cluster

OpenShift -> Prometheus/Grafana/ELK for monitoring/logging
```

Jenkins handles CI/CD activities such as dependency installation, testing, image build, registry push, OpenShift login, manifest apply, rollout, verification, and rollback on failure.

ArgoCD watches the Helm chart in Git and continuously reconciles the desired state into the OpenShift cluster.

## Tools Used

- OpenShift OCP 4.x
- Jenkins declarative pipeline
- ArgoCD GitOps
- Terraform for AWS infrastructure preparation
- Helm chart deployment
- Docker container image
- Node.js microservice
- OpenShift DeploymentConfig and Route
- ConfigMap, Secret, Service, HPA, probes
- RBAC and SCC example
- Bash scripts with `oc`
- Prometheus, Grafana, and ELK placeholders

## Repository Structure

```text
openshift-gitops-platform/
|-- README.md
|-- local-setup.md
|-- production-notes.md
|-- docker-compose.yml
|-- architecture/
|   `-- architecture.md
|-- app/
|   |-- Dockerfile
|   |-- package.json
|   `-- server.js
|-- jenkins/
|   `-- Jenkinsfile
|-- terraform/
|   |-- main.tf
|   |-- variables.tf
|   |-- outputs.tf
|   `-- README.md
|-- openshift/
|   |-- namespace.yaml
|   |-- deploymentconfig.yaml
|   |-- service.yaml
|   |-- route.yaml
|   |-- configmap.yaml
|   |-- secret.yaml
|   |-- hpa.yaml
|   |-- rbac.yaml
|   `-- scc.yaml
|-- helm/
|   `-- openshift-app/
|       |-- Chart.yaml
|       |-- values.yaml
|       `-- templates/
|           |-- deploymentconfig.yaml
|           |-- service.yaml
|           |-- route.yaml
|           |-- configmap.yaml
|           |-- secret.yaml
|           `-- hpa.yaml
|-- argocd/
|   `-- application.yaml
|-- scripts/
|   |-- deploy.sh
|   |-- rollback.sh
|   `-- drift-check.sh
|-- docs/
|   |-- interview-explanation.md
|   |-- project-summary.md
|   `-- troubleshooting.md
`-- .gitignore
```

## Application Endpoints

The sample Node.js service runs on `PORT`, defaulting to `8080`.

```text
GET /         -> OpenShift GitOps Platform Running
GET /health   -> health status
GET /version  -> app version from APP_VERSION
```

Run locally:

```bash
cd app
npm install
npm start
```

## Runnable Modes

This project supports two practical modes.

### Local Mode

Use Local Mode when you want to test the app and OpenShift manifests on your machine.

Supported options:

- `npm` for running the Node.js app directly
- Docker for running the app container locally
- Docker Compose for running only the Node.js app locally
- OpenShift Local/CRC as the preferred local OpenShift option

See [local-setup.md](local-setup.md) for full commands.

Quick app-only Docker Compose run:

```bash
docker compose up --build
```

Quick OpenShift Local/CRC flow:

```bash
oc new-project devops-gitops-demo
oc apply -f openshift/
oc get pods
oc get route
```

### Production-Ready Mode

Production-Ready Mode keeps the full DevOps platform pattern:

- Helm chart
- ArgoCD Application
- Jenkinsfile
- Terraform skeleton
- RBAC and SCC
- HPA
- ConfigMap and Secret
- OpenShift Route
- Readiness and liveness probes
- Rollback script
- Config drift-check script

See [production-notes.md](production-notes.md) for what should be changed before using this pattern in a real production environment.

## Step-by-Step Setup

1. Clone the repository.

```bash
git clone https://github.com/YOUR_USERNAME/openshift-gitops-platform.git
cd openshift-gitops-platform
```

2. Build the Docker image.

```bash
docker build -t quay.io/demo/openshift-gitops-app:latest app
```

3. Push the image to your registry.

```bash
docker push quay.io/demo/openshift-gitops-app:latest
```

4. Login to OpenShift.

```bash
oc login https://api.example.openshift.local:6443 --token=YOUR_TOKEN
```

5. Apply OpenShift manifests.

```bash
oc apply -f openshift/
```

6. Verify the rollout.

```bash
oc rollout status dc/openshift-gitops-app -n devops-gitops-demo
oc get pods,svc,route -n devops-gitops-demo
```

If your user cannot create SCC resources, apply the non-SCC manifests first and treat `openshift/scc.yaml` as a cluster-admin security example.

## Jenkins Pipeline

The Jenkinsfile includes these stages:

1. Checkout
2. Install Dependencies
3. Run Tests
4. Build Docker Image
5. Push Image
6. Login to OpenShift using `oc`
7. Apply OpenShift manifests
8. Trigger rollout
9. Verify deployment
10. Rollback on failure

Required environment variables:

```text
REGISTRY
IMAGE_NAME
IMAGE_TAG
OPENSHIFT_SERVER
OPENSHIFT_TOKEN
OPENSHIFT_PROJECT
```

Example values:

```bash
REGISTRY=quay.io/demo
IMAGE_NAME=openshift-gitops-app
IMAGE_TAG=1.0.0
OPENSHIFT_SERVER=https://api.example.openshift.local:6443
OPENSHIFT_PROJECT=devops-gitops-demo
```

## ArgoCD GitOps

The ArgoCD application is defined in `argocd/application.yaml`.

It watches:

```text
repoURL: https://github.com/your-username/openshift-gitops-platform.git
path: helm/openshift-app
targetRevision: main
```

Automated sync is enabled with:

- `prune: true` to remove resources deleted from Git
- `selfHeal: true` to correct manual cluster changes
- `CreateNamespace=true` to create the target namespace if needed

Apply the ArgoCD application:

```bash
oc apply -f argocd/application.yaml
```

## OpenShift Resources Used

This project uses OpenShift-specific resources and platform patterns:

- `DeploymentConfig` for rollout history and rollback
- `Route` for external access
- `ConfigMap` for application environment and version
- `Secret` for dummy database password
- `Service` for internal traffic routing
- `HorizontalPodAutoscaler` with CPU target of 70%
- Readiness and liveness probes using `/health`
- `ServiceAccount`, `Role`, and `RoleBinding` for RBAC
- SCC example showing restricted security posture

## Rollback Scenario

Simulate a bad release by deploying a broken image tag or incorrect config, then rollback:

```bash
./scripts/rollback.sh
```

The script runs:

```bash
oc rollout undo dc/openshift-gitops-app
oc rollout status dc/openshift-gitops-app
```

This demonstrates release recovery using OpenShift DeploymentConfig rollout history.

## Config Drift Scenario

Config drift happens when someone manually changes a live resource instead of changing Git.

Example:

```bash
oc edit configmap openshift-gitops-app-config -n devops-gitops-demo
./scripts/drift-check.sh
```

The script uses:

```bash
oc diff -f openshift/
```

This helps detect manual cluster changes and supports a GitOps operating model.

## Terraform AWS Preparation

The Terraform folder contains a lightweight AWS skeleton:

- VPC placeholder
- Public subnet placeholder
- Security group placeholder
- Optional EC2 helper node placeholder

The actual OpenShift cluster can be an existing OCP 4.x cluster, ROSA, CRC, or lab cluster.

```bash
cd terraform
terraform init
terraform fmt
terraform validate
terraform plan
```

## Monitoring and Logging Placeholders

This project includes architecture placeholders for:

- Prometheus metrics collection
- Grafana dashboard visualization
- ELK-based centralized logging

These are included to show how the platform would connect with observability tools in a real OpenShift environment.

## Screenshots

Add screenshots here after deploying:

### ArgoCD Dashboard

`docs/images/argocd-dashboard.png`

### Jenkins Pipeline

`docs/images/jenkins-pipeline.png`

### OpenShift Route

`docs/images/openshift-route.png`

### Pods Running

`docs/images/pods-running.png`

### Grafana Dashboard

`docs/images/grafana-dashboard.png`

## Interview Talking Points

- I built an OpenShift-focused CI/CD and GitOps project instead of a generic Kubernetes deployment.
- Jenkins handles build, test, image publishing, rollout, verification, and rollback.
- ArgoCD keeps the OpenShift cluster aligned with the Helm chart stored in Git.
- DeploymentConfig and Route demonstrate OpenShift-specific deployment and networking.
- ConfigMaps and Secrets separate configuration from application code.
- Probes improve reliability by allowing OpenShift to detect unhealthy containers.
- HPA demonstrates basic autoscaling based on CPU utilization.
- RBAC and SCC show awareness of OpenShift security boundaries.
- Rollback and drift-check scripts demonstrate real operational scenarios.

## Resume Bullet Points

- Built a production-like OpenShift GitOps platform using Jenkins, ArgoCD, Helm, Docker, and Terraform to automate build and deployment workflows.
- Created OpenShift resources including DeploymentConfig, Routes, ConfigMaps, Secrets, RBAC, SCC, probes, and HPA for secure and reliable application deployment.
- Implemented rollback and config-drift simulation to demonstrate real-world release management and GitOps practices.
- Standardized application deployment using Git-based manifests, Helm templates, and OpenShift automation scripts.
- Prepared AWS infrastructure placeholders with Terraform for helper-node and platform automation workflows.

## Git Commands to Push

```bash
git init
git add .
git commit -m "Initial commit: OpenShift GitOps platform"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/openshift-gitops-platform.git
git push -u origin main
```

## Final Resume Project Description

OpenShift GitOps Platform | Jenkins, ArgoCD, Terraform, Helm, Docker, OpenShift

- Built a production-like OpenShift GitOps platform using Jenkins, ArgoCD, Helm, and Terraform to automate build and deployment workflows.
- Created OpenShift resources including DeploymentConfig, Routes, ConfigMaps, Secrets, RBAC, SCC, probes, and HPA for secure and reliable application deployment.
- Implemented rollback and config-drift simulation to demonstrate real-world release management and GitOps practices.
