# Answer Questions By Reading Three Real Config Files

The folder `~/beacon-163-010-02-01` holds three files that run the `beacon` service: `compose.yaml`, `beacon.container` (a Quadlet file) and `beacon-k8s.yaml` (a Kubernetes manifest). Read them and write your answers into `answers.yaml` in the same folder, after each key.

1. Under `compose`, from `compose.yaml`, for the service `beacon`: its image (`beacon_image`), the port on the host (`beacon_host_port`), the value of `BEACON_INTERVAL` (`beacon_interval`) and the service it depends on (`beacon_depends_on`).
2. Under `quadlet`, from `beacon.container`: the port on the host (`host_port`), the path inside the container where the volume `beacon-data` is mounted (`data_volume_path`), the number of environment variables it sets (`environment_count`) and its restart policy (`restart`).
3. Under `kubernetes`, from `beacon-k8s.yaml`: the number of replicas (`replicas`), the port the container listens on (`container_port`), the port of the Service (`service_port`) and the value of `BEACON_INTERVAL` that the containers get (`interval`).

You are done when `astrona submit --watch` shows every check passing. Each answer is one value. Do not change the three configuration files; there is no cluster and no Podman on the VM.
