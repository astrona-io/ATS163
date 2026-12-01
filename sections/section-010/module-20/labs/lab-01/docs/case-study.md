# Starting Environment

The lab VM runs Ubuntu 24.04. The folder `~/beacon-163-010-02-01` holds four files:

- `compose.yaml`, a Compose file with the services `web`, `beacon` and `db`;
- `beacon.container`, a Quadlet file that runs `beacon` as a systemd service;
- `beacon-k8s.yaml`, a Kubernetes manifest with a ConfigMap, a Deployment and a Service;
- `answers.yaml`, the answer file, with every key and no values.

Read the three configuration files and write one value after each key in `answers.yaml`.
