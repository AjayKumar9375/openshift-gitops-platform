# Local Setup

This project supports two local workflows:

- OpenShift Local/CRC as the preferred local OpenShift option
- Docker Compose for running only the Node.js application locally

Use OpenShift Local when you want to test OpenShift resources such as DeploymentConfig, Route, ConfigMap, Secret, probes, HPA, RBAC, and SCC behavior. Use npm, Docker, or Docker Compose when you only want to validate the Node.js service quickly.

## Option 1: Run with npm

From the application folder:

```bash
cd app
npm install
npm start
```

Test the endpoints:

```bash
curl http://localhost:8080/
curl http://localhost:8080/health
curl http://localhost:8080/version
```

Expected root response:

```text
OpenShift GitOps Platform Running
```

## Option 2: Run with Docker

From the application folder:

```bash
cd app
docker build -t openshift-gitops-app:local .
docker run -p 8080:8080 -e PORT=8080 -e APP_VERSION=local openshift-gitops-app:local
```

Test the container:

```bash
curl http://localhost:8080/
curl http://localhost:8080/health
curl http://localhost:8080/version
```

## Option 3: Run with Docker Compose

From the repository root:

```bash
docker compose up --build
```

This mode runs only the Node.js app locally. It does not run OpenShift, Jenkins, ArgoCD, Terraform, Prometheus, Grafana, or ELK.

Stop the app:

```bash
docker compose down
```

## Option 4: Run on OpenShift Local/CRC

OpenShift Local, also known as CRC, is the preferred local option because it lets you test OpenShift-specific resources.

Start CRC:

```bash
crc setup
crc start
```

Login using the credentials printed by CRC:

```bash
oc login -u kubeadmin -p <password> https://api.crc.testing:6443
```

Create or select the project:

```bash
oc new-project devops-gitops-demo
```

Apply the manifests from the repository root:

```bash
oc apply -f openshift/
```

Check resources:

```bash
oc get pods
oc get route
```

Verify rollout:

```bash
oc rollout status dc/openshift-gitops-app -n devops-gitops-demo
```

Get the route URL:

```bash
oc get route openshift-gitops-app -n devops-gitops-demo
```

## Notes for CRC

The default image in the OpenShift manifests is:

```text
quay.io/demo/openshift-gitops-app:latest
```

For a real CRC test, replace it with an image that exists in your registry, or build and push your local image to a registry that CRC can pull from.

If your CRC user does not have permission to create SCC resources, skip `openshift/scc.yaml` and treat it as a cluster-admin security example:

```bash
oc apply -f openshift/namespace.yaml
oc apply -f openshift/configmap.yaml
oc apply -f openshift/secret.yaml
oc apply -f openshift/rbac.yaml
oc apply -f openshift/deploymentconfig.yaml
oc apply -f openshift/service.yaml
oc apply -f openshift/route.yaml
oc apply -f openshift/hpa.yaml
```
