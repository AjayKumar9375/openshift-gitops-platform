#!/usr/bin/env bash
set -euo pipefail

OPENSHIFT_PROJECT="${OPENSHIFT_PROJECT:-devops-gitops-demo}"

echo "Rolling back openshift-gitops-app to the previous DeploymentConfig revision..."
oc rollout undo dc/openshift-gitops-app -n "${OPENSHIFT_PROJECT}"

echo "Waiting for rollback rollout..."
oc rollout status dc/openshift-gitops-app -n "${OPENSHIFT_PROJECT}"

echo "Rollback complete."
