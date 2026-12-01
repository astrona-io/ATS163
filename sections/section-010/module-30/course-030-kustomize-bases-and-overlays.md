# Kustomize Bases And Overlays

**Kustomize** takes the opposite approach to Helm. There are no gaps: the shared manifest is plain, complete YAML, called the **base**. Each environment has an **overlay**, a folder that points at the base and lists the changes, called **patches**. Kustomize is also built into `kubectl`, as `kubectl apply -k`.

This page reads the base and the production overlay in your playground.

## The base is plain YAML

Print the base Deployment:

```sh
cd ~/deploy/kustomize
cat base/deployment.yaml
```

```text
apiVersion: apps/v1
kind: Deployment
metadata:
  name: relay
spec:
  replicas: 1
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
          env:
            - name: RELAY_MODE
              value: forward
```

It is a valid manifest on its own, and every YAML tool reads it:

```sh
yq '.spec.replicas' base/deployment.yaml
```

```text
1
```

Every Kustomize folder has a `kustomization.yaml` file. The one in the base lists its files under `resources`:

```sh
cat base/kustomization.yaml
```

```text
resources:
  - deployment.yaml
```

## The overlay lists the changes

Print the production overlay:

```sh
cat overlays/prod/kustomization.yaml
```

```text
resources:
  - ../../base
patches:
  - path: replicas.yaml
```

`resources` points at the base folder, two levels up. `patches` names a file with the changes:

```sh
cat overlays/prod/replicas.yaml
```

```text
apiVersion: apps/v1
kind: Deployment
metadata:
  name: relay
spec:
  replicas: 3
```

A patch is a small piece of a manifest. `apiVersion`, `kind` and `metadata.name` say which object it changes, and the rest is merged into that object. Here only `replicas` changes.

## See the result

`kustomize build overlays/prod` would print the base with the patch applied. Kustomize merges the patch into the object much as `yq` merges two mappings, so `yq` can show you the result for this simple patch:

```sh
yq '. * load("overlays/prod/replicas.yaml") | .spec.replicas' base/deployment.yaml
```

```text
3
```

The production output has `replicas: 3`; everything else, including the image `1.4`, comes from the base. For lists, such as the list of containers, Kustomize merges items by their `name`, while `yq` replaces the whole list; that is one reason to use the real tool.

## Values or overlays?

![Diagram: Helm fills the gaps of a template with values.yaml and values-prod.yaml; Kustomize applies an overlay patch to a complete base](images/values-and-overlays.svg)

| | Helm (values) | Kustomize (overlays) |
|---|---|---|
| Shared part | template with `{{ }}` gaps | plain, complete YAML |
| Per environment | a values file | an overlay with patches |
| What you can change | only what the chart makes a value | any field of any object |
| Readable as YAML | after rendering only | always |

Both are often used together: a team installs a public application with its Helm chart and keeps its own applications as Kustomize bases and overlays. You do not need to write charts or overlays yet. You can now read them and say which problem each one solves.

You can now read a Kustomize base and an overlay, and say how they differ from Helm values and templates.

## Common pitfalls

> [!WARNING]
> - A patch must name the object it changes with `apiVersion`, `kind` and `metadata.name`.
> - An overlay changes the base in its output only. The base files stay as they are.
> - `yq` replaces a whole list, Kustomize merges container lists by `name`. Use the real tool for real work.
