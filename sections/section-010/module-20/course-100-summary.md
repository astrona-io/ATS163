# Summary

A `compose.yaml` file lists services under `services`. Each service has an `image`, `ports` entries written as `"HOST:CONTAINER"`, an `environment` mapping, `volumes` entries written as `SOURCE:PATH`, and `depends_on` for the start order. Services reach each other by name.

A Quadlet `.container` file is INI style: sections in square brackets, `Key=value` lines, `#` comments and no nesting. `[Container]` holds `Image=`, `PublishPort=HOST:CONTAINER`, one `Environment=` line per variable and `Volume=`. `[Service]` and `[Install]` are systemd settings such as `Restart=` and `WantedBy=`. A key may repeat, so read the file with `grep`, not `yq -p ini`, which keeps only the last one.

A Kubernetes manifest holds one object per YAML document, each with `apiVersion`, `kind`, `metadata` and `spec`. `yq 'select(.kind == "Deployment") | ...'` picks one object. A Deployment sets `replicas` and its containers under `spec.template.spec.containers`, with `env` as a list of `name` and `value`. A Service maps its `port` to the container's `targetPort` and finds the containers by `selector` labels.

Key facts to remember:

- The first port is the host or Service side, the second the container side.
- Quadlet is not YAML: repeated keys are normal.
- `select(.kind == "...")` for one object in a multi-document manifest.
- Kubernetes `env` is a list; Compose `environment` is a mapping.

<!-- astrona:playground:destroy -->
