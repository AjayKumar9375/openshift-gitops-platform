# Interview Explanation

This project is a production-like OpenShift GitOps platform demo built around a small Node.js microservice. I created it to show how application delivery works in an OpenShift OCP 4.x environment using Jenkins for CI/CD and ArgoCD for GitOps-based deployment.

The application is containerized with Docker and runs as a non-root container on port 8080. It exposes health and version endpoints so OpenShift can use liveness and readiness probes, and teams can confirm what version is deployed.

For OpenShift, I used OpenShift-specific resources such as `DeploymentConfig` and `Route`, along with standard platform objects like `Service`, `ConfigMap`, `Secret`, `HPA`, `ServiceAccount`, `Role`, and `RoleBinding`. I also included an SCC example to show awareness of OpenShift security controls.

The Jenkins pipeline represents the CI/CD workflow. It checks out code, installs dependencies, runs tests, builds and pushes the image, logs in to OpenShift with `oc`, applies manifests, triggers the rollout, verifies the deployment, and rolls back if the deployment fails.

The ArgoCD application points to the Helm chart in the repository. This demonstrates GitOps because the desired state is stored in Git and ArgoCD keeps the OpenShift cluster aligned with that desired state using automated sync, pruning, and self-healing.

Terraform is included as an AWS preparation skeleton. It creates simple placeholder infrastructure like a VPC, subnet, security group, and optional helper node. I kept it lightweight because the actual OpenShift cluster could be an existing OCP cluster, ROSA, CRC, or a lab cluster.

The rollback and drift-check scripts show real release management practices. Rollback uses OpenShift DeploymentConfig rollout history, and drift checking uses `oc diff` to identify manual changes made directly in the cluster.

In an interview, I would explain this as a project that standardizes deployment, improves rollback readiness, reduces configuration drift, and connects CI/CD with GitOps for OpenShift workloads.
