#!/usr/bin/env bash
set -euo pipefail

OPENSHIFT_PROJECT="${OPENSHIFT_PROJECT:-devops-gitops-demo}"

echo "Checking for configuration drift between Git manifests and live OpenShift resources..."
echo "Config drift means the cluster state has changed outside Git, for example a manual oc edit."

oc project "${OPENSHIFT_PROJECT}"
oc diff -f openshift/ || {
  echo "Drift detected. Review the diff above and either revert the live change or commit the intended change to Git."
  exit 1
}

echo "No configuration drift detected."
