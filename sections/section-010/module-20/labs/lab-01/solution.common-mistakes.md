---
title: Common Mistakes
order: 1
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

The check message names the keys whose answers are wrong. It never shows the right value. Each mistake below explains one wrong key.

## The whole port mapping as the host port

`beacon_host_port: 9443:443` or `host_port: 10443:443` is the mapping, not the port. The host port is the number before the colon.

## A list instead of one value

`depends_on` in `compose.yaml` is a list, so copying it gives `beacon_depends_on: [db]` or a `- db` line. The question asks for one value: write `beacon_depends_on: db`. The check says which keys hold a list.

## The port of the wrong service

`compose.yaml` has three services. `web` publishes `8080`; the question asks about `beacon`. Query `.services.beacon` only.

## One environment variable in the Quadlet file

`yq -p ini` turns `[Container]` into a mapping, and a mapping keeps only the last `Environment=` line. Count the lines with `grep -c '^Environment=' beacon.container`.

## The logs volume instead of the data volume

`beacon.container` mounts two volumes. `data_volume_path` is the path after `beacon-data:`, not after `beacon-logs:`.

## The container port as the Service port

The Service listens on `port`, and forwards to `targetPort`, the container port. `service_port` is `443`, `container_port` is `8443`.

## The Compose interval in Kubernetes

Kubernetes does not read `compose.yaml`. Follow `envFrom` to the ConfigMap `beacon-settings` and read its `data`.

## answers.yaml no longer parses

A missing space after a colon or a changed indent breaks the file. Run `yq '.' answers.yaml`: it prints an error with the line number when the file is not valid YAML.
