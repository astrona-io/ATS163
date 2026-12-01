#!/usr/bin/env bash
# Checks that the example files and the YAML tools are in place. Grades nothing.
set -euo pipefail
sudo test -e /home/student/relay/compose.yaml
sudo test -e /home/student/relay/relay.container
sudo test -e /home/student/relay/relay-k8s.yaml
command -v jq yq >/dev/null
