# Summary

The same application runs in several environments, such as test and production, with a few settings that differ. Copying a whole manifest per environment makes the copies drift apart. The goal is to write the shared part once and only the differences per environment.

Helm uses templates and values. A chart holds templates with `{{ .Values.key }}` gaps and a `values.yaml` file with defaults. A second values file, given with `-f`, replaces only the keys it sets; nested mappings merge key by key. A template is not valid YAML until Helm renders it.

Kustomize uses bases and overlays. The base is plain, complete YAML listed in `kustomization.yaml`. An overlay points at the base under `resources` and lists `patches`, small manifests that say which object to change and what to merge into it. `kubectl apply -k` runs Kustomize.

Key facts to remember:

- Values fill gaps in a template; an overlay patches a complete base.
- With Helm, you can change only what the chart makes a value; with Kustomize, any field.
- A Helm template is text; a Kustomize base is always readable YAML.
- `yq '. * load("other.yaml")'` shows how two mappings merge.

<!-- astrona:playground:destroy -->
