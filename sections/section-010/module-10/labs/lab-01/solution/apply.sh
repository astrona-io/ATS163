#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every file is written as student.
set -euo pipefail
lab="ats-163-lab-010-01-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/probe-163-010-01-01
student_file "$workspace/report.sh" 0755 <<'FILE'
#!/bin/sh
# Sends a status report for the probe.
echo "Sending the probe report to $PROBE_STATION on port $PROBE_PORT"
echo "The access token has ${#PROBE_TOKEN} characters"
FILE
student_file "$workspace/.env" <<'FILE'
PROBE_STATION=outpost
PROBE_PORT=9090
PROBE_TOKEN=tk-7f2a91c4
FILE
student_file "$workspace/.env.example" <<'FILE'
PROBE_STATION=
PROBE_PORT=
PROBE_TOKEN=
FILE
student_file "$workspace/.gitignore" <<'FILE'
.env
FILE
