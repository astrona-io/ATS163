# Reading Real Configuration Files

Most configuration you meet at work is not written by you. It is a `compose.yaml` file in a project folder, a unit file on a server, or a Kubernetes manifest in a repository. Before you change or run any of them, you must read them: which image runs, which port is open, which settings it gets.

This module reads three files that all run the same small service, called `relay`: a Compose file, a Quadlet `.container` file and a Kubernetes manifest. You only read them. Nothing here starts a container or talks to a cluster.

## What you will learn

After this module, you can:

- find the services, images, ports, environment variables and volumes in a `compose.yaml` file;
- read a Quadlet `.container` file, an INI-style file with sections and `Key=value` lines;
- read a Kubernetes manifest with more than one document, and pick one document with `yq`;
- tell which port is the host port and which is the container port in each format.

## How the module is laid out

You start with **The Compose File**, a YAML file that describes one or more services on one machine. **The Quadlet File** shows the same service as a systemd unit for Podman, in a format that is not YAML. **The Kubernetes Manifest** shows it once more as Kubernetes objects, and a graded lab follows it.

## Before you start

You need the YAML basics: mappings, lists, nested blocks and documents separated by `---`. You also need `yq` for queries such as `yq '.name' file.yaml`, and `grep`, which prints the lines of a file that match a pattern.

You do not need Docker, Podman or Kubernetes. A container is a program that runs from an **image**, a packaged copy of the program and its files. That is all you need to know for this module.

## Your playground

Your playground is a small Ubuntu virtual machine with `jq` 1.8.2, `yq` 4.54.3 and Python 3.12 installed. Your home folder holds one folder, `relay`, with `compose.yaml`, `relay.container` and `relay-k8s.yaml`.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
