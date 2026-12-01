# One App, Many Places

Most teams run each application in more than one **environment**: a place where it runs for one purpose, such as development, test or production. The application is the same, but a few settings differ.

This page shows which settings differ and why copying whole files is a poor answer.

## What changes between environments

Take a Deployment for a service called `relay`. On the test system and in production it might differ like this:

| Setting | Test | Production |
|---|---|---|
| `replicas` | 1 | 3 |
| image tag | `1.4` | `1.5` |
| `RELAY_MODE` | `forward` | `forward` |
| everything else | same | same |

Out of about twenty lines, two differ.

## The copy problem

The quick answer is one copy of the manifest per environment: `relay-test.yaml` and `relay-prod.yaml`. It works on the first day. Then someone adds a new variable to the test copy and forgets production, or fixes a label in production only. After a few months, nobody can say which differences are on purpose and which are mistakes.

The goal is to write the shared part once and write only the differences per environment. Two families of tools do this in two different ways:

- **templating**: write the manifest once with gaps, and fill the gaps with different **values** per environment. Helm works like this.
- **patching**: write a plain, complete manifest once, the **base**, and describe the changes per environment in an **overlay**. Kustomize works like this.

## See both in your playground

List the playground folder:

```sh
cd ~/deploy
find . -type f | sort
```

```text
./helm/templates/deployment.yaml
./helm/values-prod.yaml
./helm/values.yaml
./kustomize/base/deployment.yaml
./kustomize/base/kustomization.yaml
./kustomize/overlays/prod/kustomization.yaml
./kustomize/overlays/prod/replicas.yaml
```

`find . -type f` lists every file below the current folder, and `sort` puts them in order. Both folders describe the same `relay` Deployment: the `helm` folder as a template with values, the `kustomize` folder as a base with an overlay. The next two pages read each one.

You now know the problem: a few settings differ per environment, and copies of whole files drift apart. Templating and patching both keep the shared part in one place.

## Common pitfalls

> [!WARNING]
> - Copying whole manifests per environment works on the first day and drifts apart later.
> - Only a few settings differ between environments. Keep the rest in one place.
