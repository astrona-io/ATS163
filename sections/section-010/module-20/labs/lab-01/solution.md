# Answer Questions By Reading Three Real Config Files — Solution

You solve this lab with `cat`, `grep`, `yq` and `nano`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes when its four answers are right.

## Step 1: look at the starting state

Move into the lab folder and list it:

```sh
cd ~/beacon-163-010-02-01
ls
```

```text
answers.yaml
beacon-k8s.yaml
beacon.container
compose.yaml
```

Print the answer file:

```sh
cat answers.yaml
```

```text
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
```

Every key has no value yet. Collect the answers in steps 2 to 4 and write them in step 5.

## Step 2: read compose.yaml (check `compose-answers`)

The file has three services. Ask `yq` about `beacon` only:

```sh
yq '.services.beacon.image' compose.yaml
yq '.services.beacon.ports' compose.yaml
yq '.services.beacon.environment.BEACON_INTERVAL' compose.yaml
yq '.services.beacon.depends_on' compose.yaml
```

```text
registry.example.com/space/beacon:2.1
- "9443:443"
30s
- db
```

A port mapping is `HOST:CONTAINER`, so the host port is `9443`. The answers are `registry.example.com/space/beacon:2.1`, `9443`, `30s` and `db`. The service `web` has its own port `8080`; it is not the answer.

## Step 3: read beacon.container (check `quadlet-answers`)

The Quadlet file is INI style, so read it with `grep`:

```sh
grep -E '^(PublishPort|Volume|Environment|Restart)=' beacon.container
```

```text
PublishPort=10443:443
Environment=BEACON_INTERVAL=30s
Environment=BEACON_DB=db.internal:5432
Volume=beacon-logs:/var/log/beacon
Volume=beacon-data:/var/lib/beacon
Restart=on-failure
```

`-E` lets the pattern use `|` for "or". The host port is `10443`. The volume `beacon-data` is mounted at `/var/lib/beacon`. Count the `Environment=` lines with `-c`:

```sh
grep -c '^Environment=' beacon.container
```

```text
2
```

The answers are `10443`, `/var/lib/beacon`, `2` and `on-failure`.

## Step 4: read beacon-k8s.yaml (check `kubernetes-answers`)

List the objects in the manifest:

```sh
yq '.kind' beacon-k8s.yaml
```

```text
ConfigMap
---
Deployment
---
Service
```

Pick each object with `select`:

```sh
yq 'select(.kind == "Deployment") | .spec.replicas' beacon-k8s.yaml
yq 'select(.kind == "Deployment") | .spec.template.spec.containers[0].ports' beacon-k8s.yaml
yq 'select(.kind == "Service") | .spec.ports' beacon-k8s.yaml
```

```text
2
- containerPort: 8443
- port: 443
  targetPort: 8443
```

The container listens on `8443`, and the Service listens on `443`. The container has no `env`. Print where its variables come from:

```sh
yq 'select(.kind == "Deployment") | .spec.template.spec.containers[0].envFrom' beacon-k8s.yaml
yq 'select(.kind == "ConfigMap") | .data' beacon-k8s.yaml
```

```text
- configMapRef:
    name: beacon-settings
BEACON_INTERVAL: 15s
```

The containers load the ConfigMap `beacon-settings`, so they get `15s`. The answers are `2`, `8443`, `443` and `15s`.

## Step 5: write the answers

Open the answer file:

```sh
nano answers.yaml
```

Write each answer after its key, with one space after the colon:

```text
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
```

Save with Ctrl+O and Enter, and leave with Ctrl+X. Check that the file is still valid YAML:

```sh
yq '.quadlet' answers.yaml
```

```text
host_port: 10443
data_volume_path: /var/lib/beacon
environment_count: 2
restart: on-failure
```

## Step 6: submit

When `astrona submit --watch` shows every check passing, stop it with Ctrl+C and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> - A port mapping such as `9443:443` is not a port. Write the host side only.
> - `yq -p ini` keeps only the last `Environment=` line, so it counts one variable. Count the lines with `grep -c`.
> - The `BEACON_INTERVAL` that Kubernetes containers get comes from the ConfigMap, not from `compose.yaml`.
> - Keep the space after each colon, or the file is no longer the mapping the checks read.
