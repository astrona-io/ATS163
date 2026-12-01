# The Quadlet File

On a server, a container often runs as a **systemd service**: the system starts it at boot and restarts it when it stops. Podman's **Quadlet** feature writes that service from a short file whose name ends in `.container`. Quadlet files are not YAML. They use the INI style of systemd unit files.

This page reads the Quadlet file for the same `relay` service and compares it with the Compose file.

## The INI style

Print the file:

```sh
cd ~/relay
cat relay.container
```

```text
# Runs the relay service as a systemd service with Podman
[Unit]
Description=Relay service

[Container]
Image=registry.example.com/space/relay:1.4
PublishPort=8080:80
Environment=RELAY_MODE=forward
Environment=RELAY_LOG=info
Volume=relay-data:/var/lib/relay

[Service]
Restart=always

[Install]
WantedBy=default.target
```

An INI-style file has these rules:

- a line in square brackets, such as `[Container]`, starts a **section**;
- every other line is `Key=value`, with no spaces around `=` and no quotes needed;
- a line that starts with `#` is a comment;
- there is no nesting. A key belongs to the section above it.

The same key can appear more than once. The two `Environment=` lines set two variables. In YAML, a repeated key in one mapping is an error; here it is normal.

## The sections

`grep` prints the lines that match a pattern. `^\[` matches lines that start with `[`, and `-n` adds the line numbers:

```sh
grep -n '^\[' relay.container
```

```text
2:[Unit]
5:[Container]
12:[Service]
15:[Install]
```

- `[Unit]` describes the service for systemd.
- `[Container]` is the Quadlet part: what Podman runs.
- `[Service]` holds systemd service settings. `Restart=always` starts the container again whenever it stops.
- `[Install]` says when the service starts. `WantedBy=default.target` starts it at boot, or at login for a user's own services.

## Reading the container settings

`grep` with `^Key=` finds one setting:

```sh
grep '^Image=' relay.container
grep '^PublishPort=' relay.container
grep '^Environment=' relay.container
```

```text
Image=registry.example.com/space/relay:1.4
PublishPort=8080:80
Environment=RELAY_MODE=forward
Environment=RELAY_LOG=info
```

The values mean the same as in Compose. `PublishPort=8080:80` is `HOST:CONTAINER`, like the `ports` entry. `Volume=relay-data:/var/lib/relay` mounts a named Podman volume, `relay-data`, at `/var/lib/relay`. The Compose file mounted a folder instead; both use `SOURCE:PATH IN THE CONTAINER`.

| Compose (`compose.yaml`) | Quadlet (`relay.container`) |
|---|---|
| `image:` | `Image=` |
| `ports:` entry | `PublishPort=` |
| `environment:` mapping | one `Environment=` line per variable |
| `volumes:` entry | `Volume=` |

## Why not yq?

`yq` can read INI files with `-p ini`, but it turns each section into a mapping, and a mapping can hold a key only once:

```sh
yq -p ini -o yaml '.Container' relay.container
```

```text
Image: registry.example.com/space/relay:1.4
PublishPort: 8080:80
Environment: RELAY_LOG=info
Volume: relay-data:/var/lib/relay
```

`RELAY_MODE=forward` is gone; only the last `Environment=` line is kept. For Quadlet and other systemd files, read the lines with `cat` and `grep`.

You can now read a Quadlet file: its sections, its `Key=value` lines and the container settings that match the keys of a Compose file. In a Kubernetes cluster, the same service is described once more, in YAML again.

## Common pitfalls

> [!WARNING]
> - A Quadlet file is not YAML. `yq` without `-p ini` fails on it.
> - `yq -p ini` keeps only the last value of a repeated key. Read `Environment=` and `Volume=` lines with `grep`.
> - `[Service]` and `[Install]` settings belong to systemd, not to the container.
