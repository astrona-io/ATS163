# Prerequisites

Use astrona and a terminal. Every command runs in a shell on the lab VM (virtual machine), not on your own computer.

Open a shell on the lab VM and move into the lab folder:

```sh
astrona ssh astro-ats-163-lab-010-02-01
cd ~/beacon-163-010-02-01
```

You are logged in as the `student` user. The VM runs Ubuntu 24.04 with `grep`, `nano`, jq 1.8.2, yq 4.54.3 and Python 3.12. It has no Docker, no Podman and no Kubernetes cluster: you only read the files.
