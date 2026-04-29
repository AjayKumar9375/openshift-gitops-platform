# Production Notes

This project is intentionally beginner-friendly and resume-ready. Before using the same pattern in a real production environment, update the following areas.

## Image Registry

Use a real, secured image registry such as Quay, Amazon ECR, or an internal enterprise registry.

Recommended changes:

- Enable image scanning
- Use immutable image tags or digests
- Configure registry credentials through OpenShift image pull secrets
- Avoid deploying from `latest` in production

## Secrets Management

Do not store plain Kubernetes Secret manifests with real values in Git.

Recommended options:

- Sealed Secrets
- External Secrets Operator
- HashiCorp Vault
- AWS Secrets Manager
- OpenShift GitOps-compatible secret workflows

## Resource Requests and Limits

Keep resource requests and limits for every workload.

Production values should be based on application testing, expected traffic, and cluster capacity. The included values are examples and should be tuned before production use.

## HTTPS and TLS Routes

Use HTTPS/TLS routes for external traffic.

Recommended changes:

- Use trusted certificates
- Enforce HTTPS redirects
- Validate route termination mode, such as edge, passthrough, or re-encrypt
- Use custom domains where required

## Network and Ingress Controls

Use private subnets and controlled ingress for production environments.

Recommended changes:

- Place worker nodes and internal services in private subnets
- Restrict ingress through load balancers, firewalls, WAF, or OpenShift network policies
- Limit SSH and admin access to trusted networks
- Avoid broad CIDR ranges like `0.0.0.0/0`

## Monitoring and Alerts

Use Prometheus and Grafana alerts for application and platform health.

Recommended alert examples:

- Pod restart count increasing
- Deployment rollout failure
- High CPU or memory usage
- Route availability failure
- HPA unable to scale
- Error rate or latency threshold crossed

## Centralized Logging

Use centralized logging with ELK, OpenSearch, or the enterprise logging platform used by your organization.

Recommended log practices:

- Collect application and platform logs
- Add retention policies
- Create dashboards for errors and deployment events
- Correlate logs with Jenkins and ArgoCD release activity

## Git Branch Protection and Promotion

Use Git branch protection and approval-based promotion.

Recommended changes:

- Protect `main`
- Require pull request reviews
- Require successful Jenkins or CI checks
- Use signed commits where required
- Promote changes through dev, stage, and prod using pull requests or controlled ArgoCD sync

## Environment Separation

Use separate namespaces or clusters for each environment.

Recommended namespace model:

```text
devops-gitops-dev
devops-gitops-stage
devops-gitops-prod
```

Use separate Helm values files for each environment:

```text
values-dev.yaml
values-stage.yaml
values-prod.yaml
```

## Backup and Disaster Recovery

Create a backup and disaster recovery plan before production use.

Recommended coverage:

- Application manifests and Helm charts in Git
- OpenShift namespace backup strategy
- Persistent volume backups if the app uses storage
- Registry image retention
- ArgoCD application backup
- Terraform state backup and locking
- Documented restore procedure and test schedule

## Production Readiness Summary

For real production, keep the platform pattern but replace demo values with organization-approved security, networking, observability, promotion, and recovery controls.
