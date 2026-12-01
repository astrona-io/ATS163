#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every file is written as student.
set -euo pipefail
lab="ats-163-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/beacon-163-010-02-01
student_file "$workspace/answers.yaml" <<'FILE'
# Write each answer after its key. Keep the keys as they are.
compose:
  beacon_image: registry.example.com/space/beacon:2.1
  beacon_host_port: 9443
  beacon_interval: 30s
  beacon_depends_on: db
quadlet:
  host_port: 10443
  data_volume_path: /var/lib/beacon
  environment_count: 2
  restart: on-failure
kubernetes:
  replicas: 2
  container_port: 8443
  service_port: 443
  interval: 15s
FILE
