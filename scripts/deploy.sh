#!/usr/bin/env bash
set -euo pipefail

OPENSHIFT_SERVER="${OPENSHIFT_SERVER:-https://api.example.openshift.local:6443}"
OPENSHIFT_TOKEN="${OPENSHIFT_TOKEN:-replace-me}"
OPENSHIFT_PROJECT="${OPENSHIFT_PROJECT:-devops-gitops-demo}"

echo "Logging in to OpenShift..."
oc login "${OPENSHIFT_SERVER}" --token="${OPENSHIFT_TOKEN}" --insecure-skip-tls-verify=true

echo "Applying OpenShift manifests..."
oc apply -f openshift/

echo "Selecting project ${OPENSHIFT_PROJECT}..."
oc project "${OPENSHIFT_PROJECT}"

echo "Waiting for DeploymentConfig rollout..."
oc rollout status dc/openshift-gitops-app -n "${OPENSHIFT_PROJECT}"

echo "Deployment complete."
