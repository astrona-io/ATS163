# Environment Variables

A configuration file is one way to give a program its settings. There is a second way that every program on Linux can use without reading any file: the **environment**. Containers rely on it, because a container image is built once and must run with different settings in every place.

This page shows what an environment variable is, how to set one, how a script reads it, and how to remove it again.

## What an environment variable is

An **environment variable** is a name and a value, such as `HOME=/home/student`, that a running program carries with it. Every program has a set of them, called its **environment**. When a program starts another program, the new program gets a copy of that set.

Your shell is a program too. Print one variable from its environment with `printenv`:

```sh
printenv HOME
```

```text
/home/student
```

`HOME` holds the path of your home folder. The system sets it when you log in, and programs read it to find your files. By convention, the names of environment variables use capital letters and underscores, such as `PROBE_STATION`.

## A script with its settings in the code

Move into the `probe` folder of your playground and print the first script:

```sh
cd ~/probe
cat report-v1.sh
```

```text
#!/bin/sh
# Sends a status report. Every setting is written into the code.
station=outpost
port=9090
echo "Sending the probe report to $station on port $port"
```

The station and the port are **hard-coded**: they are written into the code, so changing them means changing the program. Run it:

```sh
./report-v1.sh
```

```text
Sending the probe report to outpost on port 9090
```

## A script that reads the environment

The second script uses two environment variables, `PROBE_STATION` and `PROBE_PORT`, in place of the two values:

```sh
cat report.sh
```

```text
#!/bin/sh
# Sends a status report. The settings come from environment variables.
echo "Sending the probe report to $PROBE_STATION on port $PROBE_PORT"
```

Run it before you set anything:

```sh
./report.sh
```

```text
Sending the probe report to  on port 
```

The two values are empty. In the shell, a variable that is not set reads as empty text, and no error appears. `printenv` confirms that the variable does not exist: it prints nothing and ends with exit code 1. `$?` holds the exit code of the last command:

```sh
printenv PROBE_STATION
echo $?
```

```text
1
```

## Set a variable with export

A plain assignment, `PROBE_STATION=bridge`, creates a **shell variable**. Only the shell itself sees it, not the programs it starts. `export` turns it into an environment variable, so every program the shell starts from now on gets a copy:

```sh
export PROBE_STATION=bridge
export PROBE_PORT=8080
./report.sh
```

```text
Sending the probe report to bridge on port 8080
```

The script is the same, but its output changed. Print the variable to see its value:

```sh
printenv PROBE_STATION
```

```text
bridge
```

The picture shows what happens when `PROBE_STATION` is only a shell variable and `PROBE_PORT` is exported. The shell holds both, but a program it starts gets a copy of the environment only.

![Diagram: the shell keeps a shell variable for itself and passes a copy of its environment, with the exported variables, to report.sh](images/environment-copy.svg)

## Set a variable for one command

You can also put the assignment in front of a command, on the same line. The variable is then set for that one command only:

```sh
PROBE_STATION=scout ./report.sh
```

```text
Sending the probe report to scout on port 8080
```

The shell itself did not change. The exported value is still there:

```sh
echo "$PROBE_STATION"
```

```text
bridge
```

This form is useful to try a setting once without changing anything for the rest of the session.

## Undo: remove the variables

`unset` removes a variable from the shell and its environment:

```sh
unset PROBE_STATION PROBE_PORT
./report.sh
```

```text
Sending the probe report to  on port 
```

Variables you set with `export` live only in this shell. When you close the terminal, they are gone, and a new terminal starts without them.

## Why this matters for Cloud Native

Container tools pass settings to a container as environment variables. `docker run -e PROBE_STATION=bridge` and `podman run -e PROBE_STATION=bridge` set a variable inside the container, and a Kubernetes manifest lists variables under `env:` for each container. The program inside reads them exactly the way `report.sh` does.

You now know what an environment variable is, how to set it with `export` or for one command, how a script reads it, and how to remove it with `unset`.

## Common pitfalls

> [!WARNING]
> - A variable that is not set reads as empty text, with no error. Check it with `printenv NAME`.
> - `PROBE_STATION=bridge` on its own line sets a shell variable only. Programs see it only after `export`.
> - Write `NAME=value` with no spaces around `=`. `PROBE_PORT = 8080` runs a command called `PROBE_PORT`.
> - Variables set with `export` disappear when the terminal closes. They are not saved anywhere.
