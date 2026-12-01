#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Installs the pinned YAML tools and builds the starting state as student.
set -euo pipefail
lab="ats-163-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
install_yaml_tools
workspace=/home/student/beacon-163-010-02-01
sudo rm -rf "$workspace"
student_file "$workspace/compose.yaml" <<'FILE'
# Runs the beacon service with its web front end and its database
services:
  web:
    image: registry.example.com/space/beacon-web:3.0
    ports:
      - "8080:80"
    depends_on:
      - beacon
  beacon:
    image: registry.example.com/space/beacon:2.1
    ports:
      - "9443:443"
    environment:
      BEACON_INTERVAL: 30s
      BEACON_DB: db:5432
    depends_on:
      - db
  db:
    image: docker.io/library/postgres:17
    environment:
      POSTGRES_DB: beacon
FILE
student_file "$workspace/beacon.container" <<'FILE'
# Runs the beacon service as a systemd service with Podman
[Unit]
Description=Beacon service
After=network-online.target

[Container]
Image=registry.example.com/space/beacon:2.1
PublishPort=10443:443
Environment=BEACON_INTERVAL=30s
Environment=BEACON_DB=db.internal:5432
Volume=beacon-logs:/var/log/beacon
Volume=beacon-data:/var/lib/beacon

[Service]
Restart=on-failure

[Install]
WantedBy=default.target
FILE
student_file "$workspace/beacon-k8s.yaml" <<'FILE'
# Runs the beacon service in Kubernetes
apiVersion: v1
kind: ConfigMap
metadata:
  name: beacon-settings
data:
  BEACON_INTERVAL: 15s
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: beacon
spec:
  replicas: 2
  selector:
    matchLabels:
      app: beacon
  template:
    metadata:
      labels:
        app: beacon
    spec:
      containers:
        - name: beacon
          image: registry.example.com/space/beacon:2.1
          ports:
            - containerPort: 8443
          envFrom:
            - configMapRef:
                name: beacon-settings
---
apiVersion: v1
kind: Service
metadata:
  name: beacon
spec:
  selector:
    app: beacon
  ports:
    - port: 443
      targetPort: 8443
FILE
student_file "$workspace/answers.yaml" <<'FILE'
# Write each answer after its key. Keep the keys as they are.
compose:
  beacon_image:
  beacon_host_port:
  beacon_interval:
  beacon_depends_on:
quadlet:
  host_port:
  data_volume_path:
  environment_count:
  restart:
kubernetes:
  replicas:
  container_port:
  service_port:
  interval:
FILE
