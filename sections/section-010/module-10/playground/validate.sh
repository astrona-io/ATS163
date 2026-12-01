#!/usr/bin/env bash
# Checks that the example files and the YAML tools are in place. Grades nothing.
set -euo pipefail
sudo test -e /home/student/probe/report.sh
sudo test -e /home/student/probe/.env
sudo test -e /home/student/probe/settings.yaml
command -v jq yq >/dev/null
