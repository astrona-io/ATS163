# Guided Practice: Reading Real Config Files

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages.

## Starting state

The virtual machine runs Ubuntu 24.04 with `jq` 1.8.2, `yq` 4.54.3 and Python 3.12. You are logged in as the user `student`. Your home folder holds one folder, `relay`, with these files:

- `compose.yaml`, a Compose file with the services `relay` and `cache`;
- `relay.container`, a Quadlet file that runs `relay` as a systemd service;
- `relay-k8s.yaml`, a Kubernetes manifest with a Deployment and a Service.

There is no Docker, no Podman and no cluster. You only read the files. The terminal starts in another folder, so move into `relay` first:

```sh
cd ~/relay
```

## Things to try

1. List the services in `compose.yaml` with `yq`, and print the image, ports and environment of `relay`.
2. Print the sections of `relay.container` with `grep -n '^\['`, and find each `[Container]` setting with `grep`.
3. Compare `grep '^Environment=' relay.container` with `yq -p ini -o yaml '.Container' relay.container`.
4. Print the `kind` of every document in `relay-k8s.yaml`, then pick the Deployment and the Service with `select`.
5. Find the host or Service port and the container port in each of the three files.

## Clean up

Nothing here touches anything outside the `relay` folder. To start over, end the playground and start it again. The playground is removed when you finish the module.
