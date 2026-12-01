# Guided Practice: Values And Overlays

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages.

## Starting state

The virtual machine runs Ubuntu 24.04 with `jq` 1.8.2, `yq` 4.54.3 and Python 3.12. You are logged in as the user `student`. Your home folder holds one folder, `deploy`, with two ways to describe the same `relay` Deployment:

- `helm`, a small Helm chart: `templates/deployment.yaml`, `values.yaml` and `values-prod.yaml`;
- `kustomize`, a Kustomize `base` and an overlay in `overlays/prod`.

Helm and Kustomize are not installed. You read the files, and `yq` shows what the tools would do. The terminal starts in another folder, so move into `deploy` first:

```sh
cd ~/deploy
```

## Things to try

1. List every file with `find . -type f | sort`.
2. Print the Helm template and ask `yq` for `.spec.replicas` to see that a template is not YAML.
3. Merge the two values files with `yq '. * load("values-prod.yaml")' values.yaml` in the `helm` folder.
4. Print the base, the overlay's `kustomization.yaml` and its patch, and merge the patch into the base with `yq`.
5. Add a key such as `mode: mirror` to `values-prod.yaml` with `nano` and merge again.

## Clean up

Nothing here touches anything outside the `deploy` folder. To start over, end the playground and start it again. The playground is removed when you finish the module.
