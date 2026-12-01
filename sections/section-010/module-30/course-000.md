# Templating Preview

An application rarely runs in one place only. The same service runs on a test system with one copy and on the production system with three copies and a newer image. Its Kubernetes manifests are almost the same in each place, and copying them leads to files that drift apart.

This module explains why tools such as **Helm** and **Kustomize** exist and how their two ideas, **values** and **overlays**, solve this problem. It is a preview: you read small examples, but you do not write Helm templates or Kustomize overlays yourself. There is no lab; a quiz checks the ideas.

## What you will learn

After this module, you can:

- explain why copying a manifest for every environment causes problems;
- describe how Helm builds manifests from templates and values, and how a second values file changes some of them;
- describe how Kustomize builds manifests from a base and an overlay with patches;
- choose between the two ideas for a simple change.

## How the module is laid out

You start with **One App, Many Places**, the problem both tools solve. **Helm Values And Templates** shows a template with gaps and the values that fill them. **Kustomize Bases And Overlays** shows plain YAML that an overlay changes in place.

## Before you start

You need to know what a Kubernetes Deployment is: a YAML object that keeps a number of copies (`replicas`) of a container running, with its `image` and its environment variables under `env`. You also need `yq` for simple queries.

## Your playground

Your playground is a small Ubuntu virtual machine with `jq` 1.8.2, `yq` 4.54.3 and Python 3.12 installed. Your home folder holds one folder, `deploy`, with a small Helm chart in `helm` and a Kustomize base and overlay in `kustomize`. Helm and Kustomize are not installed; you read the files and use `yq` to see what the tools would do.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
