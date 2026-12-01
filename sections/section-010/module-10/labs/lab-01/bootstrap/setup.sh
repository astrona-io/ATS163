#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Installs the pinned YAML tools and builds the starting state as student.
set -euo pipefail
lab="ats-163-lab-010-01-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
install_yaml_tools
workspace=/home/student/probe-163-010-01-01
sudo rm -rf "$workspace"
student_file "$workspace/report.sh" 0755 <<'FILE'
#!/bin/sh
# Sends a status report for the probe.
station=outpost
port=9090
token=tk-7f2a91c4
echo "Sending the probe report to $station on port $port"
echo "The access token has ${#token} characters"
FILE
