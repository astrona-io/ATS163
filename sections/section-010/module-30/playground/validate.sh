#!/usr/bin/env bash
# Checks that the example files and the YAML tools are in place. Grades nothing.
set -euo pipefail
sudo test -e /home/student/deploy/helm/values.yaml
sudo test -e /home/student/deploy/helm/templates/deployment.yaml
sudo test -e /home/student/deploy/kustomize/overlays/prod/replicas.yaml
command -v jq yq >/dev/null
