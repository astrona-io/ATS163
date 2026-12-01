# Helm Values And Templates

**Helm** is a package manager for Kubernetes. A Helm package is called a **chart**: a folder with templates for the manifests and a file with default values. Helm fills the templates with the values and sends the result to the cluster.

This page reads the small chart in your playground. A real chart also has a `Chart.yaml` file with its name and version; this one shows only the two parts that matter here.

## A template has gaps

Print the template:

```sh
cd ~/deploy/helm
cat templates/deployment.yaml
```

```text
apiVersion: apps/v1
kind: Deployment
metadata:
  name: relay
spec:
  replicas: {{ .Values.replicas }}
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
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          env:
            - name: RELAY_MODE
              value: {{ .Values.mode | quote }}
```

Each `{{ ... }}` is a gap. `.Values.replicas` means "the `replicas` key of the values", and `.Values.image.tag` the `tag` key inside `image`. `| quote` puts the value in double quotes.

A template is text, not YAML. Ask `yq` for the replicas:

```sh
yq '.spec.replicas' templates/deployment.yaml
```

```text
{? {.Values.replicas: ''} : ''}
```

YAML reads `{{` as the start of flow mappings, so the result is nonsense. Only the output of Helm, after the gaps are filled, is a Kubernetes manifest. That is also why YAML tools and editors often mark Helm templates as errors.

## Values fill the gaps

Print the default values:

```sh
cat values.yaml
```

```text
replicas: 1
image:
  repository: registry.example.com/space/relay
  tag: "1.4"
mode: forward
```

With these values, Helm writes `replicas: 1` and the image `registry.example.com/space/relay:1.4`. The tag is quoted so that a tag such as `1.10` stays text and does not become the number `1.1`.

## A second values file changes some of them

For production, you do not copy `values.yaml`. You write only the keys that differ:

```sh
cat values-prod.yaml
```

```text
replicas: 3
image:
  tag: "1.5"
```

Helm reads `values.yaml` first and then the file you give it with `-f`, as in `helm install relay ./helm -f helm/values-prod.yaml`, run from the `deploy` folder. A key in the second file replaces the same key in the first, and nested mappings merge key by key. `yq` can show the merged result with its `*` (merge) operator and `load`, which reads a second file:

```sh
yq '. * load("values-prod.yaml")' values.yaml
```

```text
replicas: 3
image:
  repository: registry.example.com/space/relay
  tag: "1.5"
mode: forward
```

`image.repository` and `mode` come from `values.yaml`; `replicas` and `image.tag` come from `values-prod.yaml`. With these values, Helm writes `replicas: 3` and the image `registry.example.com/space/relay:1.5`.

## When Helm fits

Helm fits when many people install the same application with their own settings. The chart author decides which settings are values, and users change only those. The price is that the templates are harder to read than plain YAML, and a setting that is not a value cannot be changed without editing the chart.

You can now read a small Helm chart: a template with gaps, the default values that fill them, and a second values file that replaces only some of them.

## Common pitfalls

> [!WARNING]
> - A Helm template is not YAML until Helm renders it. Do not check it with `yq` or a YAML linter.
> - A second values file replaces only the keys it sets. Do not copy the whole `values.yaml` into it.
> - Quote image tags such as `"1.10"`, or YAML reads them as numbers.
