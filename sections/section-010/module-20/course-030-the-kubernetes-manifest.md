# The Kubernetes Manifest

Kubernetes runs containers on a group of machines, called a **cluster**. You describe what should run in YAML files called **manifests**, and Kubernetes makes the cluster match them. One manifest file often holds several objects, one YAML document each.

This page reads the manifest for the `relay` service. You do not need a cluster: a manifest is a YAML file, and `yq` reads it like any other.

## Two documents in one file

Print the file:

```sh
cd ~/relay
cat relay-k8s.yaml
```

```text
# Runs three copies of the relay service in Kubernetes
apiVersion: apps/v1
kind: Deployment
metadata:
  name: relay
  labels:
    app: relay
spec:
  replicas: 3
  selector:
    matchLabels:
      app: relay
  template:
    metadata:
      labels:
        app: relay
    spec:
      containers:
        - name: relay
          image: registry.example.com/space/relay:1.4
          ports:
            - containerPort: 80
          env:
            - name: RELAY_MODE
              value: forward
---
apiVersion: v1
kind: Service
metadata:
  name: relay
spec:
  selector:
    app: relay
  ports:
    - port: 8080
      targetPort: 80
```

The `---` line splits the file into two documents. Every Kubernetes object starts with the same four keys:

- `apiVersion`, the version of the Kubernetes API that defines the object;
- `kind`, the type of object;
- `metadata`, with at least the `name`;
- `spec`, what the object should look like.

A query on the file runs once per document:

```sh
yq '.kind' relay-k8s.yaml
```

```text
Deployment
---
Service
```

## Pick one document

`select` keeps only the documents for which a condition is true. Pick the Deployment and print its number of copies:

```sh
yq 'select(.kind == "Deployment") | .spec.replicas' relay-k8s.yaml
```

```text
3
```

A **Deployment** keeps a number of identical copies, called **replicas**, of a container running. The container settings sit deep inside, under `spec.template.spec.containers`, a list:

```sh
yq 'select(.kind == "Deployment") | .spec.template.spec.containers[0].image' relay-k8s.yaml
yq 'select(.kind == "Deployment") | .spec.template.spec.containers[0].env' relay-k8s.yaml
```

```text
registry.example.com/space/relay:1.4
- name: RELAY_MODE
  value: forward
```

`env` is a list of mappings, each with `name` and `value`, not a mapping of names to values as in Compose.

## The ports

The ports are split across the two objects. The container says which port the program listens on:

```sh
yq 'select(.kind == "Deployment") | .spec.template.spec.containers[0].ports' relay-k8s.yaml
```

```text
- containerPort: 80
```

A **Service** gives the replicas one stable address. `port` is the port the Service listens on, and `targetPort` the container port it forwards to:

```sh
yq 'select(.kind == "Service") | .spec.ports' relay-k8s.yaml
```

```text
- port: 8080
  targetPort: 80
```

The Service finds its containers by label. Its `selector` matches the labels in the Deployment's `template`:

```sh
yq 'select(.kind == "Service") | .spec.selector' relay-k8s.yaml
```

```text
app: relay
```

## Settings in a ConfigMap

Many manifests keep the settings out of the Deployment, in a third object called a **ConfigMap**. Its `data` is a mapping of names to text values. The container then loads every entry as an environment variable with `envFrom`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: relay-settings
data:
  RELAY_MODE: forward
---
# In the Deployment, under spec.template.spec.containers[0]:
envFrom:
  - configMapRef:
      name: relay-settings
```

To find the value a container gets, follow the name: `envFrom` names the ConfigMap `relay-settings`, and its `data` holds `RELAY_MODE: forward`. A query such as `yq 'select(.kind == "ConfigMap") | .data'` prints the values.

## Three files, one service

All three files run the same image with the same setting and send port 8080 to port 80 in the container:

| | Compose | Quadlet | Kubernetes |
|---|---|---|---|
| Format | YAML | INI style | YAML, several documents |
| Image | `image:` | `Image=` | `containers[].image` |
| Ports | `"8080:80"` | `PublishPort=8080:80` | Service `port: 8080`, `targetPort: 80` |
| Variables | `environment:` mapping | `Environment=` lines | `env:` list of `name`/`value` |
| Copies | one | one | `replicas: 3` |

You can now read a Kubernetes manifest: pick one object with `select`, find the image, the replicas and the variables of a Deployment, and follow the ports from the Service to the container.

## Common pitfalls

> [!WARNING]
> - A query without `select` runs on every document and prints `null` for the ones without that key.
> - The Service `port` is not the container port. `targetPort` is.
> - Kubernetes `env` is a list of `name` and `value`. A variable can also come from a ConfigMap through `envFrom`.
