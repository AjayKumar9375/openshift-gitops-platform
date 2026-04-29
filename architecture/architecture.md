# Architecture

## Text-Based Diagram

```text
Developer
   |
   v
GitHub Repository
   |
   v
Jenkins Pipeline
   |
   v
Docker Image Registry
   |
   v
OpenShift Project: devops-gitops-demo
   |
   +--> DeploymentConfig
   +--> Service
   +--> Route
   +--> ConfigMap
   +--> Secret
   +--> RBAC
   +--> SCC policy example
   +--> HPA

GitHub Manifests / Helm Chart
   |
   v
ArgoCD Application
   |
   v
OpenShift Cluster

OpenShift Cluster
   |
   +--> Prometheus metrics placeholder
   +--> Grafana dashboard placeholder
   +--> ELK logging placeholder
```

## Flow

1. A developer pushes application and platform changes to GitHub.
2. Jenkins checks out the code, installs dependencies, runs tests, builds the Docker image, and pushes it to the registry.
3. Jenkins logs in to OpenShift using `oc`, applies manifests, triggers a rollout, and verifies the DeploymentConfig.
4. ArgoCD watches the Helm chart path and reconciles OpenShift resources from Git.
5. OpenShift exposes the app using a Route and manages runtime reliability with probes and HPA.
6. Monitoring and logging integrations are represented as placeholders for Prometheus, Grafana, and ELK.
