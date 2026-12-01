# The Compose File

Docker Compose and Podman Compose start one or more containers on one machine from a single YAML file, usually called `compose.yaml`. Many projects ship such a file so that anyone can start the whole application with one command. Reading it tells you what the project runs.

This page reads the Compose file in your playground with `cat` and `yq`.

## The whole file

Move into the `relay` folder and print the file:

```sh
cd ~/relay
cat compose.yaml
```

```text
# Runs the relay service and its cache on one machine
services:
  relay:
    image: registry.example.com/space/relay:1.4
    ports:
      - "8080:80"
    environment:
      RELAY_MODE: forward
      RELAY_CACHE: cache:6379
    volumes:
      - ./data:/var/lib/relay
    depends_on:
      - cache
  cache:
    image: docker.io/library/redis:7.4
```

The top-level key is `services`, a mapping. Each key under it is the name of one service, and each service becomes a running container. List the names:

```sh
yq '.services | keys' compose.yaml
```

```text
- relay
- cache
```

## The image

`image` names the image the container runs. Print the image of `relay`:

```sh
yq '.services.relay.image' compose.yaml
```

```text
registry.example.com/space/relay:1.4
```

An image reference has three parts: the registry `registry.example.com`, the path `space/relay`, and after the last `:` the **tag** `1.4`, which usually names the version. The colon is not followed by a space, so YAML reads the whole reference as one string.

## Ports

`ports` is a list of port mappings. Each entry is `HOST:CONTAINER`: the first number is the port on the machine, the second the port inside the container.

```sh
yq '.services.relay.ports' compose.yaml
```

```text
- "8080:80"
```

The `relay` program listens on port 80 inside its container, and the machine forwards its own port 8080 to it. The quotes matter: YAML 1.1 reads some unquoted `NUMBER:NUMBER` values as numbers in base 60, so Compose files quote port mappings. `cache` has no `ports` key, so `yq` prints `null`: it is reachable from the other services but not from outside the machine.

```sh
yq '.services.cache.ports' compose.yaml
```

```text
null
```

## Environment and volumes

`environment` sets environment variables in the container, as `NAME=value` pairs written as a mapping:

```sh
yq '.services.relay.environment' compose.yaml
```

```text
RELAY_MODE: forward
RELAY_CACHE: cache:6379
```

`cache:6379` uses the service name as a host name: Compose lets services reach each other by name. `volumes` mounts storage into the container, again as `SOURCE:PATH IN THE CONTAINER`:

```sh
yq '.services.relay.volumes' compose.yaml
```

```text
- ./data:/var/lib/relay
```

The folder `data` next to `compose.yaml` appears inside the container as `/var/lib/relay`.

## Start order

`depends_on` lists the services that must start first:

```sh
yq '.services.relay.depends_on' compose.yaml
```

```text
- cache
```

`docker compose up` would start `cache` and then `relay`. You do not run it here; reading the file is enough to know what it would do.

You can now read a Compose file: the services, the image of each one, its ports as `HOST:CONTAINER`, its environment variables, its volumes and its start order. The same service can also run on a server without Compose, as a systemd service.

## Common pitfalls

> [!WARNING]
> - A port entry is `HOST:CONTAINER`. Do not read the container port as the port on the machine.
> - Query the right service. `.services.web.ports` and `.services.beacon.ports` are different answers.
> - Keep port mappings quoted when you write them, so no YAML parser reads them as numbers.
