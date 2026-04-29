# Troubleshooting

## oc login failed

Check that `OPENSHIFT_SERVER` points to the correct API URL and that `OPENSHIFT_TOKEN` is valid.

```bash
oc login "$OPENSHIFT_SERVER" --token="$OPENSHIFT_TOKEN"
```

If TLS fails in a lab environment, confirm the cluster certificate or use `--insecure-skip-tls-verify=true` only for demos.

## Route not accessible

Confirm the Route was created and mapped to the Service.

```bash
oc get route -n devops-gitops-demo
oc describe route openshift-gitops-app -n devops-gitops-demo
oc get endpoints openshift-gitops-app -n devops-gitops-demo
```

If endpoints are empty, the Service selector may not match the pod labels.

## Pod CrashLoopBackOff

Check pod logs and events.

```bash
oc get pods -n devops-gitops-demo
oc logs <pod-name> -n devops-gitops-demo
oc describe pod <pod-name> -n devops-gitops-demo
```

Common causes include an invalid command, missing environment variables, failed probes, or security context restrictions.

## Image pull error

Check that the image exists and the cluster can access the registry.

```bash
oc describe pod <pod-name> -n devops-gitops-demo
```

For private registries, create an image pull secret and link it to the service account.

```bash
oc secrets link openshift-gitops-app-sa <pull-secret-name> --for=pull -n devops-gitops-demo
```

## ArgoCD sync failed

Open the ArgoCD application details and check the failed resource message.

Common causes:

- Missing namespace permissions
- Helm template error
- OpenShift API resource not available
- SCC creation attempted without cluster-admin permissions

Validate the Helm chart locally:

```bash
helm template openshift-gitops-app helm/openshift-app
```

## RBAC permission issue

Check the service account and role binding.

```bash
oc get sa,role,rolebinding -n devops-gitops-demo
oc auth can-i get pods --as system:serviceaccount:devops-gitops-demo:openshift-gitops-app-sa -n devops-gitops-demo
```

Grant only the permissions the workload needs. Avoid using cluster-admin for application service accounts.
