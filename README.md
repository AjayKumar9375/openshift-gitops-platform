# OpenShift GitOps Platform

This is a hands-on DevOps project that shows how I would package and deploy a small application on OpenShift using a CI/CD and GitOps workflow.

The project is built around a simple Node.js service, but the focus is the platform work around it: Jenkins pipeline design, OpenShift manifests, Helm, ArgoCD, Terraform placeholders, RBAC, SCC, health checks, autoscaling, rollback, and drift detection.

I created this as a practical resume project for OpenShift OCP 4.x, Jenkins, ArgoCD, Terraform, Docker, Helm, AWS, Prometheus, Grafana, ELK, RBAC, SCC, and Bash automation.

## Why This Project

In many teams, deployments still depend on manual steps: someone builds an image, updates a YAML file, applies it to the cluster, and then tries to fix things quickly if the release breaks.

This project models a cleaner workflow:

- Jenkins builds and deploys the application.
- OpenShift runs the workload with platform-native resources.
- ArgoCD keeps the desired state aligned with Git.
- Scripts are included for rollback and config drift checks.
- Terraform provides a safe AWS infrastructure starting point without creating expensive resources by default.

The main goal is not to claim a huge production system. The goal is to show a realistic deployment pattern that can be explained clearly in an interview.

## Architecture

```text
Developer -> GitHub -> Jenkins -> Docker Image Registry -> OpenShift

GitHub Manifests / Helm Chart -> ArgoCD -> OpenShift Cluster

OpenShift -> Prometheus / Grafana / ELK placeholders
```

Jenkins is responsible for the CI/CD flow: checkout, dependency install, test, image build, image push, OpenShift login, manifest apply, rollout, verification, and rollback on failure.

ArgoCD is used for the GitOps side. It watches the Helm chart in this repository and reconciles the OpenShift cluster from Git.

## Tech Stack

- OpenShift OCP 4.x
- Jenkins declarative pipeline
- ArgoCD
- Helm
- Docker
- Terraform
- AWS infrastructure placeholders
- Node.js
- OpenShift DeploymentConfig and Route
- ConfigMap, Secret, Service, HPA, probes
- RBAC and SCC example
- Bash scripts using `oc`
- Monitoring and logging placeholders for Prometheus, Grafana, and ELK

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

## Application

The demo app is intentionally small so the DevOps workflow stays easy to follow.

Endpoints:

```text
GET /         -> OpenShift GitOps Platform Running
GET /health   -> health status
GET /version  -> app version from APP_VERSION
```

Run it locally:

```bash
cd app
npm install
npm start
```

On Windows PowerShell, if `npm` is blocked by execution policy, use:

```powershell
npm.cmd install
npm.cmd start
```

## Local Mode

Local Mode is for testing the app before working with OpenShift.

You can run it with:

- npm
- Docker
- Docker Compose
- OpenShift Local / CRC

Docker Compose from the repo root:

```bash
docker compose up --build
```

OpenShift Local / CRC flow:

```bash
oc new-project devops-gitops-demo
oc apply -f openshift/
oc get pods
oc get route
```

Full local instructions are in [local-setup.md](local-setup.md).

## OpenShift Deployment

The OpenShift manifests are stored in the `openshift/` folder.

They include:

- Namespace: `devops-gitops-demo`
- DeploymentConfig with 2 replicas
- Service exposing port 8080
- Route for external access
- ConfigMap for `APP_ENV` and `APP_VERSION`
- Secret with a dummy base64 password
- Readiness and liveness probes on `/health`
- HPA with min 2, max 5, CPU target 70%
- ServiceAccount, Role, and RoleBinding
- SCC example for restricted security context discussion

Apply the manifests:

```bash
oc apply -f openshift/
```

Check rollout:

```bash
oc rollout status dc/openshift-gitops-app -n devops-gitops-demo
oc get pods,svc,route -n devops-gitops-demo
```

Note: `openshift/scc.yaml` may require cluster-admin permission. If your user cannot create SCC resources, treat it as a security example and apply the other manifests first.

## Jenkins Pipeline

The Jenkinsfile is written as a declarative pipeline and includes these stages:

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

Expected variables:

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

The ArgoCD application is defined here:

```text
argocd/application.yaml
```

It points to the Helm chart:

```text
path: helm/openshift-app
```

Automated sync is enabled with:

- prune
- self-heal
- namespace creation

Apply it with:

```bash
oc apply -f argocd/application.yaml
```

Before using it in your own GitHub repo, update the `repoURL` in `argocd/application.yaml`.

## Helm Chart

The Helm chart is in:

```text
helm/openshift-app
```

It templates the main OpenShift resources for the app:

- DeploymentConfig
- Service
- Route
- ConfigMap
- Secret
- HPA

Render it locally:

```bash
helm template openshift-gitops-app helm/openshift-app
```

## Terraform

The Terraform folder is a lightweight AWS preparation skeleton.

It includes placeholders for:

- VPC
- Public subnet
- Security group
- Optional EC2 helper node

It does not create a full OpenShift cluster. In a real setup, the cluster could be an existing OCP 4.x cluster, ROSA, CRC, or a lab cluster.

Commands:

```bash
cd terraform
terraform init
terraform fmt
terraform validate
terraform plan
```

The optional helper node is disabled by default to avoid unnecessary cost.

## Rollback

Rollback is handled with OpenShift DeploymentConfig rollout history.

```bash
./scripts/rollback.sh
```

The script runs:

```bash
oc rollout undo dc/openshift-gitops-app
oc rollout status dc/openshift-gitops-app
```

This is useful for explaining how failed releases can be recovered without manually rebuilding the whole deployment.

## Config Drift Check

Config drift happens when someone changes live cluster resources directly instead of changing Git.

Example:

```bash
oc edit configmap openshift-gitops-app-config -n devops-gitops-demo
./scripts/drift-check.sh
```

The script uses:

```bash
oc diff -f openshift/
```

This demonstrates how GitOps teams can detect and correct manual cluster changes.

## Production Notes

This repository is safe for learning and demonstration, but real production would need additional hardening.

Important production changes:

- Use a real registry such as Quay, ECR, or an internal registry.
- Avoid `latest`; use immutable tags or image digests.
- Use Sealed Secrets, External Secrets, Vault, or AWS Secrets Manager.
- Tune resource requests and limits using real workload data.
- Use trusted TLS certificates for Routes.
- Use private subnets and controlled ingress.
- Add Prometheus and Grafana alerts.
- Send logs to ELK or another centralized logging platform.
- Protect Git branches and require pull request approvals.
- Separate dev, stage, and prod namespaces.
- Create a backup and disaster recovery plan.

More detail is in [production-notes.md](production-notes.md).

## Screenshots

Add screenshots after running the project:

- ArgoCD dashboard: `docs/images/argocd-dashboard.png`
- Jenkins pipeline: `docs/images/jenkins-pipeline.png`
- OpenShift route: `docs/images/openshift-route.png`
- Pods running: `docs/images/pods-running.png`
- Grafana dashboard: `docs/images/grafana-dashboard.png`

## What I Would Explain in an Interview

I would explain this project as an OpenShift-focused CI/CD and GitOps workflow.

The Node.js app is only the sample workload. The main work is the deployment design: Jenkins builds and pushes the image, OpenShift runs it through DeploymentConfig and Route, ArgoCD keeps the Helm chart synced from Git, and the scripts demonstrate rollback and config drift detection.

I would also mention that the project includes RBAC, SCC, probes, HPA, ConfigMaps, Secrets, and Terraform placeholders because these are the pieces that usually come up in real platform work.

## Resume Bullets

- Built a production-like OpenShift GitOps platform using Jenkins, ArgoCD, Helm, Docker, and Terraform to standardize CI/CD and GitOps deployment workflows.
- Created OpenShift resources including DeploymentConfig, Route, ConfigMap, Secret, RBAC, SCC, probes, and HPA for secure and reliable application delivery.
- Implemented rollback and config-drift simulation using OpenShift rollout commands and `oc diff` to demonstrate release management and GitOps operations.
- Prepared Terraform AWS infrastructure placeholders for VPC, subnet, security group, and optional automation helper node.

## Push to GitHub

```bash
git init
git add .
git commit -m "Initial commit: OpenShift GitOps platform"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/openshift-gitops-platform.git
git push -u origin main
```

## Project Description

OpenShift GitOps Platform | Jenkins, ArgoCD, Terraform, Helm, Docker, OpenShift

- Built a production-like OpenShift GitOps platform using Jenkins, ArgoCD, Helm, and Terraform to automate build and deployment workflows.
- Created OpenShift resources including DeploymentConfig, Routes, ConfigMaps, Secrets, RBAC, SCC, probes, and HPA for secure and reliable application deployment.
- Implemented rollback and config-drift simulation to demonstrate real-world release management and GitOps practices.
